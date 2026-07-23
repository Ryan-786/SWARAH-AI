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
  bool _isStarting = false;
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
      onError: (_) {
        if (_keepListening) {
          unawaited(_restartListeningIfNeeded());
        }
      },
    );
    return _initialized;
  }

  Future<bool> startListening({
    required String keyword,
    required KeywordBurstCallback onKeywordBurst,
    ValueChanged<String>? onTranscript,
  }) async {
    final isReady = await initialize();
    if (!isReady) {
      return false;
    }

    _keepListening = true;
    _activeKeyword = _normalize(keyword);
    _callback = onKeywordBurst;
    _transcriptCallback = onTranscript;

    if (_speechToText.isListening || _isStarting) {
      return true;
    }

    _isStarting = true;
    try {
      await _speechToText.listen(
        onResult: _handleResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
          pauseFor: const Duration(seconds: 4),
          listenFor: const Duration(seconds: 45),
        ),
      );
      return true;
    } catch (_) {
      _keepListening = false;
      return false;
    } finally {
      _isStarting = false;
    }
  }

  Future<void> stopListening() async {
    _keepListening = false;
    _isStarting = false;
    _burstCount = 0;
    _lastTriggerAt = null;
    try {
      await _speechToText.stop();
    } catch (_) {
      await _speechToText.cancel();
    }
  }

  Future<void> _restartListeningIfNeeded() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!_keepListening ||
        _speechToText.isListening ||
        _isStarting ||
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

    if (_normalize(transcript).contains(keyword)) {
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

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
