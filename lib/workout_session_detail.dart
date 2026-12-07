/// Một bài tập trong buổi tập (giống InvoiceDetails của Trek Bikes).
/// activityName, caloPerMinute chỉ có khi lấy bằng JOIN với activityType.
class WorkoutSessionDetail {
  final int? id;
  final int sessionId;
  final int activityTypeId;
  final String? activityName;
  final double? caloPerMinute;
  final int minutes;
  final double calories;
  WorkoutSessionDetail({
    this.id,
    required this.sessionId,
    required this.activityTypeId,
    this.activityName,
    this.caloPerMinute,
    required this.minutes,
    required this.calories,
  });
  factory WorkoutSessionDetail.fromMap(Map<String, dynamic> map) {
    return WorkoutSessionDetail(
      id: map['id'],
      sessionId: map['sessionId'],
      activityTypeId: map['activityTypeId'],
      activityName: map.containsKey('activityName')
          ? map['activityName']
          : null,
      caloPerMinute: map.containsKey('caloPerMinute')
          ? (map['caloPerMinute'] as num).toDouble()
          : null,
      minutes: map['minutes'],
      calories: (map['calories'] as num).toDouble(),
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'sessionId': sessionId,
      'activityTypeId': activityTypeId,
      'minutes': minutes,
      'calories': calories,
    };
  }
}
