/// Một lần đo chỉ số cơ thể của một hồ sơ: cân nặng, chiều cao (bắt buộc)
/// và nhịp tim, huyết áp, ghi chú (tùy chọn).
class BodyMetric {
  final int? id;
  final String profileId;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm
  final double weight; // kg
  final double height; // cm
  final int? heartRate; // nhịp/phút (bpm) - tùy chọn
  final int? systolic; // huyết áp tâm thu (mmHg) - tùy chọn
  final int? diastolic; // huyết áp tâm trương (mmHg) - tùy chọn
  final String? note; // ghi chú tình trạng lúc đo - tùy chọn

  BodyMetric({
    this.id,
    required this.profileId,
    required this.date,
    required this.time,
    required this.weight,
    required this.height,
    this.heartRate,
    this.systolic,
    this.diastolic,
    this.note,
  });

  factory BodyMetric.fromMap(Map<String, dynamic> map) {
    return BodyMetric(
      id: map['id'],
      profileId: map['profileId'],
      date: map['date'],
      time: map['time'],
      weight: (map['weight'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      heartRate: (map['heartRate'] as num?)?.toInt(),
      systolic: (map['systolic'] as num?)?.toInt(),
      diastolic: (map['diastolic'] as num?)?.toInt(),
      note: map['note'],
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'date': date,
      'time': time,
      'weight': weight,
      'height': height,
      'heartRate': heartRate,
      'systolic': systolic,
      'diastolic': diastolic,
      'note': note,
    };
  }
}
