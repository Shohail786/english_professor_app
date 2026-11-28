import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum SpeechState {
  idle,
  speaking,
  paused,
  stopped,
  error,
}

class SpeechService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  SpeechState state = SpeechState.idle;

  String language = 'en-IN';
  double speechRate = 0.45;

  bool _stopRequested = false;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    await _tts.setLanguage(language);
    await _tts.setSpeechRate(speechRate);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    await _tts.awaitSpeakCompletion(true);
    await _tts.setQueueMode(0);

    _tts.setStartHandler(() {
      state = SpeechState.speaking;
      notifyListeners();
    });

    _tts.setCompletionHandler(() {
      if (!_stopRequested) {
        state = SpeechState.idle;
        notifyListeners();
      }
    });

    _tts.setPauseHandler(() {
      state = SpeechState.paused;
      notifyListeners();
    });

    _tts.setCancelHandler(() {
      if (_stopRequested) {
        state = SpeechState.stopped;
        notifyListeners();
      }
    });

    _tts.setErrorHandler((message) {
      debugPrint('TTS error: $message');
      state = SpeechState.error;
      notifyListeners();
    });

    _initialized = true;
  }

  Future<void> setLanguage(String locale) async {
    language = locale;
    await initialize();
    await _tts.setLanguage(locale);
  }

  Future<void> setRate(double rate) async {
    speechRate = rate.clamp(0.0, 1.0);
    await initialize();
    await _tts.setSpeechRate(speechRate);
  }

  // Split text without cutting words in half.
  List<String> _splitText(String text, int maxLength) {
    final words = text.split(RegExp(r'\s+'));
    final chunks = <String>[];
    var current = StringBuffer();

    for (final word in words) {
      if (word.isEmpty) continue;

      final addition = current.isEmpty ? word : ' $word';

      if (current.length + addition.length > maxLength && current.isNotEmpty) {
        chunks.add(current.toString());
        current = StringBuffer();
      }

      current.write(current.isEmpty ? word : ' $word');
    }

    if (current.isNotEmpty) {
      chunks.add(current.toString());
    }

    return chunks;
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    await initialize();
    await stop();

    _stopRequested = false;

    // Leave room below the Android engine's maximum.
    final chunks = _splitText(text.trim(), 2500);

    try {
      for (final chunk in chunks) {
        if (_stopRequested) break;

        state = SpeechState.speaking;
        notifyListeners();

        await _tts.speak(chunk);

        if (_stopRequested) break;
      }

      if (!_stopRequested) {
        state = SpeechState.idle;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Speech failed: $e');
      state = SpeechState.error;
      notifyListeners();
    }
  }

  Future<void> pause() async {
    if (state != SpeechState.speaking) return;

    await _tts.pause();
    state = SpeechState.paused;
    notifyListeners();
  }

  Future<void> stop() async {
    _stopRequested = true;
    await _tts.stop();

    state = SpeechState.stopped;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopRequested = true;
    _tts.stop();
    super.dispose();
  }
}
