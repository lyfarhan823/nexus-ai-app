import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Real Speech-to-Text service backed by `speech_to_text` and `permission_handler`.
class SttService extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();

  bool _isAvailable = false;
  bool _isListening = false;
  double _soundLevel = 0.0;
  String _lastWords = '';
  String? _lastError;

  bool get isAvailable => _isAvailable;
  bool get isListening => _isListening;
  double get soundLevel => _soundLevel;
  String get lastWords => _lastWords;
  String? get lastError => _lastError;

  Future<bool> initialize() async {
    try {
      final micStatus = await Permission.microphone.request();
      if (!micStatus.isGranted && !kIsWeb) {
        _lastError = 'Microphone permission is required for voice commands.';
        notifyListeners();
        return false;
      }

      _isAvailable = await _speech.initialize(
        onStatus: (status) {
          if (status == 'notListening' || status == 'done') {
            _isListening = false;
            _soundLevel = 0.0;
            notifyListeners();
          }
        },
        onError: (error) {
          _isListening = false;
          _soundLevel = 0.0;
          _lastError = error.errorMsg;
          notifyListeners();
        },
      );
      _lastError = _isAvailable ? null : 'Speech recognition unavailable on this device.';
      notifyListeners();
      return _isAvailable;
    } catch (e) {
      _lastError = 'Voice input unavailable: $e';
      _isAvailable = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> startListening({
    required String localeId,
    required ValueChanged<String> onResult,
  }) async {
    if (!_isAvailable) {
      final ok = await initialize();
      if (!ok) return false;
    }

    _lastWords = '';
    _lastError = null;
    _isListening = true;
    notifyListeners();

    try {
      await _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          onResult(_lastWords);
          notifyListeners();
        },
        onSoundLevelChange: (level) {
          _soundLevel = ((level + 10) / 20).clamp(0.0, 1.0);
          notifyListeners();
        },
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(seconds: 45),
          pauseFor: const Duration(seconds: 4),
        ),
      );
      return true;
    } catch (e) {
      _isListening = false;
      _lastError = 'Failed to start listening: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    _soundLevel = 0.0;
    try {
      await _speech.stop();
    } catch (_) {}
    notifyListeners();
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }
}
