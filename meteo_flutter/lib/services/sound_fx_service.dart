import 'package:flutter_tts/flutter_tts.dart';

class SoundFxService {
  SoundFxService._();
  static final SoundFxService _instance = SoundFxService._();
  factory SoundFxService() => _instance;

  final FlutterTts _tts = FlutterTts();
  bool _enabled = true;
  bool _configured = false;
  bool _isSpeaking = false;

  bool get isEnabled => _enabled;

  void setEnabled(bool value) {
    _enabled = value;
    if (!value) {
      _tts.stop();
    }
  }

  Future<void> playClick({String? message}) async {
    if (!_enabled || message == null || message.trim().isEmpty) {
      return;
    }
    await _speak(message);
  }

  Future<void> speakExplorer() => _speak('Ouverture de l exploration meteo.');

  Future<void> speakLoadingStep(String stepMessage) => _speak(stepMessage);

  Future<void> speakRestart() => _speak('Reinitialisation des donnees meteo.');

  Future<void> _configureIfNeeded() async {
    if (_configured) {
      return;
    }
    try {
      await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(0.47);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      _tts.setStartHandler(() => _isSpeaking = true);
      _tts.setCompletionHandler(() => _isSpeaking = false);
      _tts.setCancelHandler(() => _isSpeaking = false);
      _tts.setErrorHandler((_) => _isSpeaking = false);
    } catch (_) {
      // Ignore: on garde un comportement silencieux en cas d'echec TTS.
    }
    _configured = true;
  }

  Future<void> _speak(String text) async {
    if (!_enabled || text.trim().isEmpty) {
      return;
    }
    if (_isSpeaking) {
      return;
    }
    try {
      await _configureIfNeeded();
      await _tts.speak(text);
    } catch (_) {
      // Le TTS n'est pas bloquant pour l'application.
    }
  }

  Future<void> dispose() => _tts.stop();
}
