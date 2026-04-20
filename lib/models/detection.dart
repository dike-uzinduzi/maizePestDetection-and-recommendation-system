class Detection {
  final String detectionId;
  final String farmerId;
  final String farmId;
  final String pest;
  final double confidence;
  final String imagePath;
  final DateTime date;

  Detection({
    required this.detectionId,
    required this.farmerId,
    required this.farmId,
    required this.pest,
    required this.confidence,
    required this.imagePath,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'detectionId': detectionId,
      'farmerId': farmerId,
      'farmId': farmId,
      'pest': pest,
      'confidence': confidence,
      'imagePath': imagePath,
      'date': date.toIso8601String(),
    };
  }

  factory Detection.fromMap(Map<String, dynamic> map) {
    return Detection(
      detectionId: map['detectionId'],
      farmerId: map['farmerId'] ?? '',
      farmId: map['farmId'] ?? '',
      pest: map['pest'],
      confidence: (map['confidence'] as num).toDouble(),
      imagePath: map['imagePath'],
      date: DateTime.parse(map['date']),
    );
  }
}