/// Mục tiêu cân nặng của một hồ sơ.
/// startWeight là cân nặng lúc đặt mục tiêu, dùng để tính tiến độ.
class Goal {
  final int? id;
  final String profileId;
  final double startWeight;
  final double targetWeight;
  final String createdDate; // yyyy-MM-dd
  Goal({
    this.id,
    required this.profileId,
    required this.startWeight,
    required this.targetWeight,
    required this.createdDate,
  });
  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'],
      profileId: map['profileId'],
      startWeight: (map['startWeight'] as num).toDouble(),
      targetWeight: (map['targetWeight'] as num).toDouble(),
      createdDate: map['createdDate'],
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'startWeight': startWeight,
      'targetWeight': targetWeight,
      'createdDate': createdDate,
    };
  }
}
