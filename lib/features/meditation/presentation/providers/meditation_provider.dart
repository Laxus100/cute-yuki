import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../../core/services/groq_service.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../../chat/presentation/providers/chat_provider.dart';
import '../../../voice/presentation/voice_provider.dart';

class MeditationState {
  final bool isLoading;
  final String? error;
  
  // Guided Mode
  final String? script;
  
  // Audio State
  final bool isPlaying;
  final Duration position;
  final Duration duration;

  // Timer Mode
  final bool isTimerMode;
  final int selectedTimerMinutes;
  final Duration timeRemaining;
  final bool isTimerRunning;
  final String selectedAmbientSound;

  const MeditationState({
    this.isLoading = false,
    this.error,
    this.script,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isTimerMode = false,
    this.selectedTimerMinutes = 5,
    this.timeRemaining = Duration.zero,
    this.isTimerRunning = false,
    this.selectedAmbientSound = 'Rain',
  });

  MeditationState copyWith({
    bool? isLoading,
    String? error,
    String? script,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    bool? isTimerMode,
    int? selectedTimerMinutes,
    Duration? timeRemaining,
    bool? isTimerRunning,
    String? selectedAmbientSound,
  }) {
    return MeditationState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // Don't preserve errors across actions
      script: script ?? this.script,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isTimerMode: isTimerMode ?? this.isTimerMode,
      selectedTimerMinutes: selectedTimerMinutes ?? this.selectedTimerMinutes,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      isTimerRunning: isTimerRunning ?? this.isTimerRunning,
      selectedAmbientSound: selectedAmbientSound ?? this.selectedAmbientSound,
    );
  }
}

class MeditationNotifier extends StateNotifier<MeditationState> {
  final Ref _ref;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _timer;

  MeditationNotifier(this._ref) : super(const MeditationState()) {
    _initAudio();
  }

  void _initAudio() {
    _audioPlayer.onPlayerStateChanged.listen((playerState) {
      if (mounted) {
        state = state.copyWith(isPlaying: playerState == PlayerState.playing);
      }
    });
    
    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        state = state.copyWith(duration: newDuration);
      }
    });

    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        state = state.copyWith(position: newPosition);
      }
    });
  }

  void setMode(bool isTimerMode) {
    stop(); // Stop anything running before switching modes
    state = MeditationState(
      isTimerMode: isTimerMode,
      selectedTimerMinutes: state.selectedTimerMinutes,
    );
  }

  void setTimerMinutes(int minutes) {
    if (state.isTimerRunning) return;
    state = state.copyWith(selectedTimerMinutes: minutes, timeRemaining: Duration(minutes: minutes));
  }

  void setAmbientSound(String sound) {
    state = state.copyWith(selectedAmbientSound: sound);
  }

  Future<void> setAudioSource({double volume = 0.5}) async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.setVolume(volume);
    try {
      if (state.selectedAmbientSound == 'Rain') {
        await _audioPlayer.play(AssetSource('audio/calm.mp3'));
      } else if (state.selectedAmbientSound == 'Night') {
        await _audioPlayer.play(AssetSource('audio/night.mp3'));
      } else if (state.selectedAmbientSound == 'Wind') {
        await _audioPlayer.play(AssetSource('audio/wind.mp3'));
      } else if (state.selectedAmbientSound == 'Campfire') {
        await _audioPlayer.play(AssetSource('audio/campfire.mp3'));
      } else if (state.selectedAmbientSound == 'Flute') {
        await _audioPlayer.play(AssetSource('audio/flute.mp3'));
      }
    } catch (_) {}
  }

  Future<void> startTimerMeditation() async {
    if (state.isTimerRunning) return;

    await _ref.read(voiceProvider.notifier).stop();

    state = state.copyWith(
      isTimerRunning: true,
      timeRemaining: Duration(minutes: state.selectedTimerMinutes),
      error: null,
    );

    await setAudioSource();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timeRemaining.inSeconds > 0) {
        state = state.copyWith(timeRemaining: state.timeRemaining - const Duration(seconds: 1));
      } else {
        stop();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _audioPlayer.pause();
    state = state.copyWith(isTimerRunning: false);
  }

  void resumeTimer() {
    if (state.timeRemaining.inSeconds > 0 && !state.isTimerRunning) {
      _audioPlayer.resume();
      state = state.copyWith(isTimerRunning: true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (state.timeRemaining.inSeconds > 0) {
          state = state.copyWith(timeRemaining: state.timeRemaining - const Duration(seconds: 1));
        } else {
          stop();
        }
      });
    }
  }

  Future<void> generateGuidedMeditation(String focus) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final apiKey = await SecureStorageService.getApiKey();
      if (apiKey == null || apiKey.isEmpty) {
        state = state.copyWith(isLoading: false, error: 'Please set your API key in Settings first.');
        return;
      }
      final groqService = GroqService(apiKey: apiKey);
      final mood = _ref.read(personalityEngineProvider).name;
      
      final systemPrompt = '''
You are Yuki, a loving AI companion guiding a meditation session. The user wants to focus on: $focus.
Your current mood is $mood.

CRITICAL RULES:
- Write a short, soothing guided meditation script.
- Keep it under 150 words.
- Use calming, loving language.
- DO NOT use markdown, emojis, or formatting. Just plain text.
''';

      final response = await groqService.sendMessage(messages: [
        GroqMessage(role: 'system', content: systemPrompt),
        GroqMessage(role: 'user', content: "Guide me through a meditation for $focus."),
      ]);

      state = state.copyWith(script: response.trim(), isLoading: false);
      
      // Auto-read the meditation slowly
      final voiceNotifier = _ref.read(voiceProvider.notifier);
      await voiceNotifier.setSpeed(0.4); // Slower for meditation
      await voiceNotifier.speak(response.trim());
      
      // Play soft ambient music behind the voice
      await setAudioSource(volume: 0.15);
      
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Oops! I had trouble creating the meditation.');
    }
  }

  Future<void> toggleAudio() async {
    if (state.isPlaying) {
      await _audioPlayer.pause();
      await _ref.read(voiceProvider.notifier).pause();
    } else {
      if (state.script != null) {
        _ref.read(voiceProvider.notifier).speak(state.script!);
      }
      await _audioPlayer.resume();
    }
  }
  
  Future<void> stop() async {
    _timer?.cancel();
    await _audioPlayer.stop();
    await _ref.read(voiceProvider.notifier).stop();
    // Keep mode and selected time, reset active states
    state = MeditationState(
      isTimerMode: state.isTimerMode,
      selectedTimerMinutes: state.selectedTimerMinutes,
      timeRemaining: Duration(minutes: state.selectedTimerMinutes),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

final meditationProvider = StateNotifierProvider<MeditationNotifier, MeditationState>((ref) {
  return MeditationNotifier(ref);
});
