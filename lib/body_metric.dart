/// Một lần đo cân nặng và chiều cao của một hồ sơ (từ đó tính BMI).
class BodyMetric {
  final int? id;
  final String profileId;
  final String date; // yyyy-MM-dd
  final double weight; // kg
  final double height; // cm
  BodyMetric({
    this.id,
    required this.profileId,
    required this.date,
    required this.weight,
    required this.height,
  });
  factory BodyMetric.fromMap(Map<String, dynamic> map) {
    return BodyMetric(
      id: map['id'],
      profileId: map['profileId'],
      date: map['date'],
      weight: (map['weight'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'date': date,
      'weight': weight,
      'height': height,
    };
  }
}
