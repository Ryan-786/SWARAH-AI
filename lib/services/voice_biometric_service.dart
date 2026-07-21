import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/voice_profile.dart';

final voiceBiometricServiceProvider = Provider<VoiceBiometricService>((ref) {
  return const VoiceBiometricService();
});

class VoiceBiometricService {
  const VoiceBiometricService();

  VoiceProfile registerSample({
    required String samplePhrase,
    required double threshold,
  }) {
    final embedding = _embeddingFor(samplePhrase);
    return VoiceProfile(
      embedding: embedding,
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
    final cosine = _cosineSimilarity(profile.embedding, incoming);
    final lengthBonus = _lengthSimilarity(profile.samplePhrase, samplePhrase);
    final score = (cosine * 0.8) + (lengthBonus * 0.2);
    return score.clamp(0, 1);
  }

  List<double> _embeddingFor(String input) {
    final normalized = input.trim().toLowerCase();
    if (normalized.isEmpty) {
      return List<double>.filled(24, 0);
    }

    final values = List<double>.filled(24, 0);
    for (var index = 0; index < normalized.length; index++) {
      final charCode = normalized.codeUnitAt(index);
      values[index % values.length] += charCode / 255;
    }

    final tokenScore = normalized.split(RegExp(r'\s+')).length.toDouble();
    values[0] += tokenScore / 8;

    final norm = sqrt(values.fold(0.0, (sum, value) => sum + value * value));
    if (norm == 0) {
      return values;
    }

    return values.map((value) => value / norm).toList();
  }

  double _lengthSimilarity(String a, String b) {
    final left = a.trim().toLowerCase();
    final right = b.trim().toLowerCase();
    if (left.isEmpty || right.isEmpty) {
      return 0;
    }

    final maxLength = max(left.length, right.length);
    if (maxLength == 0) {
      return 0;
    }

    return 1 - (left.length - right.length).abs() / maxLength;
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
