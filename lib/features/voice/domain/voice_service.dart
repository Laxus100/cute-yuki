import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _isSpeaking = false;
  bool _isListening = false;

  double _volume = 0.8;
  double _speed = 0.5;
  double _pitch = 1.0;

  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;

  double get volume => _volume;
  double get speed => _speed;
  double get pitch => _pitch;

  Future<void> initialize() async {
    await _tts.setLanguage('en-US');
    await _tts.setVolume(_volume);
    await _tts.setSpeechRate(_speed);
    await _tts.setPitch(_pitch);

    _tts.setStartHandler(() {
      _isSpeaking = true;
    });
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
    });
    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
    });
    _tts.setCancelHandler(() {
      _isSpeaking = false;
    });
  }

  // ======== TTS Controls ========

  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    
    // Remove emojis before passing to TTS
    final cleanText = text.replaceAll(RegExp(
      r'[\u{1F600}-\u{1F64F}\u{1F300}-\u{1F5FF}\u{1F680}-\u{1F6FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}\u{1F900}-\u{1F9FF}\u{1FA70}-\u{1FAFF}]',
      unicode: true,
    ), '').trim();

    if (cleanText.isEmpty) return;
    await stop();
    await _tts.setVolume(_volume);
    await _tts.setSpeechRate(_speed);
    await _tts.setPitch(_pitch);
    await _tts.speak(cleanText);
    _isSpeaking = true;
  }

  Future<List<Map<String, String>>> getVoices() async {
    try {
      final List<dynamic>? voices = await _tts.getVoices;
      if (voices == null) return [];
      
      final List<Map<String, String>> result = [];
      for (final dynamic voice in voices) {
        if (voice is Map) {
          final locale = voice['locale']?.toString() ?? '';
          if (locale.startsWith('en')) {
            result.add({
              'name': voice['name']?.toString() ?? '',
              'locale': locale,
            });
          }
        }
      }
      return result;
    } catch (e) {
      return [];
    }
  }

  Future<void> setVoice(Map<String, String> voice) async {
    await _tts.setVoice(voice);
  }

  Future<void> pause() async {
    await _tts.pause();
    _isSpeaking = false;
  }

  Future<void> stop() async {
    await _tts.stop();
    _isSpeaking = false;
  }

  // ======== Voice Settings ========

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    await _tts.setVolume(_volume);
  }

  Future<void> setSpeed(double value) async {
    _speed = value.clamp(0.1, 2.0);
    await _tts.setSpeechRate(_speed);
  }

  Future<void> setPitch(double value) async {
    _pitch = value.clamp(0.5, 2.0);
    await _tts.setPitch(_pitch);
  }

  // ======== STT Controls ========

  Future<bool> initializeSTT() async {
    return await _stt.initialize(
      onError: (error) {
        _isListening = false;
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
        }
      },
    );
  }

  Future<void> startListening({
    required Function(String text) onResult,
  }) async {
    if (_isListening) return;

    final available = await initializeSTT();
    if (!available) return;

    _isListening = true;
    await _stt.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
          _isListening = false;
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
    _isListening = false;
  }

  void dispose() {
    _tts.stop();
    _stt.stop();
  }
}
