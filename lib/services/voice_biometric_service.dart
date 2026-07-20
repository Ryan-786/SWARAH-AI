import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/voice_profile.dart';

final voiceBiometricServiceProvider = Provider<VoiceBiometricService>((ref) {
  return const VoiceBiometricService();
});

class VoiceBiometricService {
  const VoiceBiometricService();

  // Placeholder deterministic embeddings keep the architecture ready for a real TFLite model.
  VoiceProfile registerSample({
    required String samplePhrase,
    required double threshold,
  }) {
    return VoiceProfile(
      embedding: _embeddingFor(samplePhrase),
      samplePhrase: samplePhrase,
      createdAt: DateTime.now(),
      threshold: threshold,
      lastSimilarity: 1,
    );
  }

  double compare({
    required VoiceProfile profile,
    required String samplePhrase,
  }) {
    final incoming = _embeddingFor(samplePhrase);
    final similarity = _cosineSimilarity(profile.embedding, incoming);
    return similarity.clamp(0, 1);
  }

  List<double> _embeddingFor(String input) {
    final normalized = input.trim().toLowerCase();
    if (normalized.isEmpty) {
      return List<double>.filled(16, 0);
    }

    final values = List<double>.filled(16, 0);
    for (var index = 0; index < normalized.codeUnits.length; index++) {
      values[index % values.length] += normalized.codeUnits[index] / 255;
    }

    final norm = sqrt(
      values.fold<double>(0, (sum, value) => sum + value * value),
    );
    if (norm == 0) {
      return values;
    }

    return values.map((value) => value / norm).toList();
  }

  double _cosineSimilarity(List<double> a, List<double> b) {
    if (a.isEmpty || b.isEmpty || a.length != b.length) {
      return 0;
    }

    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    for (var index = 0; index < a.length; index++) {
      dot += a[index] * b[index];
      normA += a[index] * a[index];
      normB += b[index] * b[index];
    }

    final denominator = sqrt(normA) * sqrt(normB);
    if (denominator == 0) {
      return 0;
    }

    return dot / denominator;
  }
}
