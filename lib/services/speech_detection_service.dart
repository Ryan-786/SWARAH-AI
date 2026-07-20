import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

final speechDetectionServiceProvider = Provider<SpeechDetectionService>((ref) {
  return SpeechDetectionService();
});

typedef KeywordBurstCallback =
    Future<void> Function(int count, String transcript);

class SpeechDetectionService {
  final SpeechToText _speechToText = SpeechToText();

  bool _initialized = false;
  bool _keepListening = false;
  String? _activeKeyword;
  KeywordBurstCallback? _callback;
  ValueChanged<String>? _transcriptCallback;
  DateTime? _lastTriggerAt;
  int _burstCount = 0;

  Future<bool> initialize() async {
    if (_initialized) {
      return true;
    }

    _initialized = await _speechToText.initialize(
      onStatus: (status) {
        if (_keepListening && (status == 'done' || status == 'notListening')) {
          unawaited(_restartListeningIfNeeded());
        }
      },
    );
    return _initialized;
  }

  Future<void> startListening({
    required String keyword,
    required KeywordBurstCallback onKeywordBurst,
    ValueChanged<String>? onTranscript,
  }) async {
    final isReady = await initialize();
    if (!isReady) {
      return;
    }

    _keepListening = true;
    _activeKeyword = keyword.toLowerCase();
    _callback = onKeywordBurst;
    _transcriptCallback = onTranscript;

    if (_speechToText.isListening) {
      return;
    }

    await _speechToText.listen(
      onResult: _handleResult,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
        pauseFor: const Duration(seconds: 4),
        listenFor: const Duration(minutes: 1),
      ),
    );
  }

  Future<void> stopListening() async {
    _keepListening = false;
    _burstCount = 0;
    _lastTriggerAt = null;
    await _speechToText.stop();
  }

  Future<void> _restartListeningIfNeeded() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!_keepListening ||
        _speechToText.isListening ||
        _activeKeyword == null ||
        _callback == null) {
      return;
    }

    await startListening(
      keyword: _activeKeyword!,
      onKeywordBurst: _callback!,
      onTranscript: _transcriptCallback,
    );
  }

  Future<void> _handleResult(SpeechRecognitionResult result) async {
    final transcript = result.recognizedWords.trim();
    _transcriptCallback?.call(transcript);

    final keyword = _activeKeyword;
    if (keyword == null || transcript.isEmpty) {
      return;
    }

    if (transcript.toLowerCase().contains(keyword)) {
      final now = DateTime.now();
      if (_lastTriggerAt == null ||
          now.difference(_lastTriggerAt!) > const Duration(seconds: 10)) {
        _burstCount = 0;
      }

      _burstCount += 1;
      _lastTriggerAt = now;

      if (_callback != null) {
        await _callback!.call(_burstCount, transcript);
      }
    }
  }
}
