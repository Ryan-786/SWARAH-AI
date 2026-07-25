import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

class TtsService {
  TtsService() {
    _tts
      ..setLanguage('en-US')
      ..setSpeechRate(0.46)
      ..setVolume(1.0);
  }

  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String message) async {
    await _tts.stop();
    await _tts.speak(message);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
