class VoiceProfile {
  const VoiceProfile({
    required this.embedding,
    required this.samplePhrase,
    required this.createdAt,
    required this.threshold,
    this.lastSimilarity = 0,
  });

  final List<double> embedding;
  final String samplePhrase;
  final DateTime createdAt;
  final double threshold;
  final double lastSimilarity;

  VoiceProfile copyWith({
    List<double>? embedding,
    String? samplePhrase,
    DateTime? createdAt,
    double? threshold,
    double? lastSimilarity,
  }) {
    return VoiceProfile(
      embedding: embedding ?? this.embedding,
      samplePhrase: samplePhrase ?? this.samplePhrase,
      createdAt: createdAt ?? this.createdAt,
      threshold: threshold ?? this.threshold,
      lastSimilarity: lastSimilarity ?? this.lastSimilarity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'embedding': embedding,
      'samplePhrase': samplePhrase,
      'createdAt': createdAt.toIso8601String(),
      'threshold': threshold,
      'lastSimilarity': lastSimilarity,
    };
  }

  factory VoiceProfile.fromJson(Map<String, dynamic> json) {
    return VoiceProfile(
      embedding: (json['embedding'] as List<dynamic>? ?? const [])
          .map((value) => (value as num).toDouble())
          .toList(),
      samplePhrase: json['samplePhrase'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      threshold: (json['threshold'] as num?)?.toDouble() ?? 0.82,
      lastSimilarity: (json['lastSimilarity'] as num?)?.toDouble() ?? 0,
    );
  }
}
