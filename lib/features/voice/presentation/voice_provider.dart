import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/voice_service.dart';

class VoiceState {
  final bool isSpeaking;
  final bool isListening;
  final double volume;
  final double speed;
  final double pitch;
  final bool autoRead;
  final List<Map<String, String>> availableVoices;
  final Map<String, String>? selectedVoice;

  const VoiceState({
    this.isSpeaking = false,
    this.isListening = false,
    this.volume = 0.8,
    this.speed = 0.5,
    this.pitch = 1.0,
    this.autoRead = true,
    this.availableVoices = const [],
    this.selectedVoice,
  });

  VoiceState copyWith({
    bool? isSpeaking,
    bool? isListening,
    double? volume,
    double? speed,
    double? pitch,
    bool? autoRead,
    List<Map<String, String>>? availableVoices,
    Map<String, String>? selectedVoice,
  }) {
    return VoiceState(
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isListening: isListening ?? this.isListening,
      volume: volume ?? this.volume,
      speed: speed ?? this.speed,
      pitch: pitch ?? this.pitch,
      autoRead: autoRead ?? this.autoRead,
      availableVoices: availableVoices ?? this.availableVoices,
      selectedVoice: selectedVoice ?? this.selectedVoice,
    );
  }
}

class VoiceNotifier extends StateNotifier<VoiceState> {
  final VoiceService _service = VoiceService();

  VoiceNotifier() : super(const VoiceState()) {
    _init();
  }

  Future<void> _init() async {
    await _service.initialize();
    await loadVoices();
  }

  Future<void> loadVoices() async {
    final voices = await _service.getVoices();
    if (mounted) {
      state = state.copyWith(availableVoices: voices);
      
      if (state.selectedVoice == null) {
        final targetVoice = voices.firstWhere(
          (v) => v['name'] == 'en-in-x-enc-local',
          orElse: () => voices.firstWhere(
            (v) => v['locale']!.toLowerCase().contains('en-in') || v['locale']!.toLowerCase().contains('en_in'),
            orElse: () => voices.isNotEmpty ? voices.first : {},
          ),
        );
        
        if (targetVoice.isNotEmpty) {
          await setVoice(targetVoice);
        }
      }
    }
  }

  Future<void> setVoice(Map<String, String> voice) async {
    await _service.setVoice(voice);
    if (mounted) {
      state = state.copyWith(selectedVoice: voice);
    }
  }

  VoiceService get service => _service;

  Future<void> speak(String text) async {
    await _service.speak(text);
    state = state.copyWith(isSpeaking: true);
    // Wait for completion
    Future.delayed(Duration(milliseconds: (text.length * 80).clamp(500, 30000)), () {
      if (mounted) {
        state = state.copyWith(isSpeaking: false);
      }
    });
  }

  Future<void> stop() async {
    await _service.stop();
    state = state.copyWith(isSpeaking: false);
  }

  Future<void> pause() async {
    await _service.pause();
    state = state.copyWith(isSpeaking: false);
  }

  Future<void> startListening({required Function(String) onResult}) async {
    state = state.copyWith(isListening: true);
    await _service.startListening(onResult: (text) {
      state = state.copyWith(isListening: false);
      onResult(text);
    });
  }

  Future<void> stopListening() async {
    await _service.stopListening();
    state = state.copyWith(isListening: false);
  }

  Future<void> setVolume(double value) async {
    await _service.setVolume(value);
    state = state.copyWith(volume: value);
  }

  Future<void> setSpeed(double value) async {
    await _service.setSpeed(value);
    state = state.copyWith(speed: value);
  }

  Future<void> setPitch(double value) async {
    await _service.setPitch(value);
    state = state.copyWith(pitch: value);
  }

  void toggleAutoRead() {
    state = state.copyWith(autoRead: !state.autoRead);
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}

final voiceProvider = StateNotifierProvider<VoiceNotifier, VoiceState>((ref) {
  return VoiceNotifier();
});
