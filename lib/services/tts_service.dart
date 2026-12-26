import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/app_models.dart';

/// Real Text-to-Speech wrapper around `flutter_tts` supporting Hindi and English.
class TtsService extends ChangeNotifier {
  TtsService() {
    _initHandlers();
  }

  final FlutterTts _tts = FlutterTts();
  Timer? _progressTimer;

  bool _initialized = false;
  bool _isSpeaking = false;
  bool _isPaused = false;
  String? _activeMessageId;
  double _progress = 0.0;
  Duration _elapsed = Duration.zero;
  Duration _estimatedTotal = const Duration(seconds: 12);

  bool get isSpeaking => _isSpeaking;
  bool get isPaused => _isPaused;
  String? get activeMessageId => _activeMessageId;
  double get progress => _progress;
  Duration get elapsed => _elapsed;
  Duration get estimatedTotal => _estimatedTotal;

  void _initHandlers() {
    _tts.setStartHandler(() {
      _isSpeaking = true;
      _isPaused = false;
      _startProgressTicker();
      notifyListeners();
    });

    _tts.setCompletionHandler(() {
      _stopProgressTicker();
      _isSpeaking = false;
      _isPaused = false;
      _progress = 1.0;
      _elapsed = _estimatedTotal;
      notifyListeners();
      // Reset active pill softly after completion.
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!_isSpeaking) {
          _activeMessageId = null;
          _progress = 0.0;
          _elapsed = Duration.zero;
          notifyListeners();
        }
      });
    });

    _tts.setCancelHandler(() {
      _stopProgressTicker();
      _isSpeaking = false;
      _isPaused = false;
      _activeMessageId = null;
      _progress = 0.0;
      _elapsed = Duration.zero;
      notifyListeners();
    });

    _tts.setPauseHandler(() {
      _stopProgressTicker();
      _isPaused = true;
      _isSpeaking = false;
      notifyListeners();
    });

    _tts.setContinueHandler(() {
      _isPaused = false;
      _isSpeaking = true;
      _startProgressTicker();
      notifyListeners();
    });

    _tts.setErrorHandler((_) {
      _stopProgressTicker();
      _isSpeaking = false;
      _isPaused = false;
      _activeMessageId = null;
      notifyListeners();
    });
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _tts.awaitSpeakCompletion(false);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (_) {
      // Safe fallback in headless test environments.
    }
  }

  Future<void> applySettings(VoiceSettings settings) async {
    await _ensureInitialized();
    try {
      await _tts.setLanguage(settings.localeId);
      // flutter_tts Android rate uses 0.5 as normal on some engines; map 0.8-2.0
      // smoothly to a comfortable range (0.45 to 0.95).
      final mappedRate = (settings.speechSpeed * 0.48).clamp(0.35, 1.0);
      await _tts.setSpeechRate(mappedRate);
      await _tts.setPitch(settings.gender == 'Male' ? 0.92 : 1.06);

      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        final langPrefix = settings.localeId.split('-').first.toLowerCase();
        final wantMale = settings.gender == 'Male';
        Map<String, String>? matched;

        for (final v in rawVoices) {
          if (v is! Map) continue;
          final name = (v['name'] ?? '').toString();
          final locale = (v['locale'] ?? '').toString();
          if (!locale.toLowerCase().startsWith(langPrefix)) continue;

          final lowerName = name.toLowerCase();
          final looksMale = lowerName.contains('male') ||
              lowerName.contains('-b') ||
              lowerName.contains('-d') ||
              lowerName.contains('rishi') ||
              lowerName.contains('hemant');
          final looksFemale = lowerName.contains('female') ||
              lowerName.contains('-a') ||
              lowerName.contains('-c') ||
              lowerName.contains('kalpana') ||
              lowerName.contains('heera');

          if ((wantMale && looksMale) || (!wantMale && looksFemale)) {
            matched = {'name': name, 'locale': locale};
            break;
          }
          matched ??= {'name': name, 'locale': locale};
        }
        if (matched != null) {
          await _tts.setVoice(matched);
        }
      }
    } catch (_) {
      // Device TTS may not expose voice lists on emulators/desktop.
    }
  }

  Future<void> toggleSpeakMessage({
    required String messageId,
    required String text,
    required VoiceSettings settings,
  }) async {
    await _ensureInitialized();
    final cleanText = _sanitizeForSpeech(text);
    if (cleanText.isEmpty) return;

    if (_activeMessageId == messageId && _isSpeaking) {
      await stop();
      return;
    }

    await stop();
    await applySettings(settings);

    final words = cleanText.split(RegExp(r'\s+')).length;
    final baseSeconds = (words / (2.5 * settings.speechSpeed)).ceil().clamp(3, 180);
    _estimatedTotal = Duration(seconds: baseSeconds);
    _elapsed = Duration.zero;
    _progress = 0.0;
    _activeMessageId = messageId;
    _isSpeaking = true;
    _isPaused = false;
    _startProgressTicker();
    notifyListeners();

    try {
      await _tts.speak(cleanText);
    } catch (_) {
      // Fallback gracefully if platform engine isn't present.
    }
  }

  Future<void> speakSample(VoiceSettings settings) async {
    final isHindi = settings.localeId.toLowerCase().startsWith('hi');
    final sample = isHindi
        ? 'नमस्ते! मैं Nexus AI हूँ, आपका ऑटोनॉमस AI एजेंट वर्कस्पेस।'
        : 'Hello! I am Nexus AI, powered by the Antigravity autonomous agent engine.';
    await toggleSpeakMessage(
      messageId: '__voice_sample__',
      text: sample,
      settings: settings,
    );
  }

  Future<void> stop() async {
    _stopProgressTicker();
    _isSpeaking = false;
    _isPaused = false;
    _activeMessageId = null;
    _progress = 0.0;
    _elapsed = Duration.zero;
    try {
      await _tts.stop();
    } catch (_) {}
    notifyListeners();
  }

  void _startProgressTicker() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!_isSpeaking) {
        timer.cancel();
        return;
      }
      _elapsed += const Duration(milliseconds: 200);
      final totalMs = _estimatedTotal.inMilliseconds;
      _progress = totalMs > 0 ? (_elapsed.inMilliseconds / totalMs).clamp(0.0, 0.98) : 0.0;
      notifyListeners();
    });
  }

  void _stopProgressTicker() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  String _sanitizeForSpeech(String text) {
    return text
        .replaceAll(RegExp(r'```[\s\S]*?```'), ' code snippet ')
        .replaceAll(RegExp(r'[`*_#\[\]]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  void dispose() {
    _stopProgressTicker();
    _tts.stop();
    super.dispose();
  }
}
