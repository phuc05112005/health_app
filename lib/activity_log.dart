/// Một lần tập luyện của thành viên.
/// activityName và caloPerMinute chỉ có khi lấy bằng JOIN với activityType.
class ActivityLog {
  final int? id;
  final String profileId;
  final int activityTypeId;
  final String? activityName;
  final double? caloPerMinute;
  final String date; // yyyy-MM-dd
  final int minutes;
  ActivityLog({
    this.id,
    required this.profileId,
    required this.activityTypeId,
    this.activityName,
    this.caloPerMinute,
    required this.date,
    required this.minutes,
  });
  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'],
      profileId: map['profileId'],
      activityTypeId: map['activityTypeId'],
      activityName: map.containsKey('activityName') ? map['activityName'] : null,
      caloPerMinute: map.containsKey('caloPerMinute')
          ? (map['caloPerMinute'] as num).toDouble()
          : null,
      date: map['date'],
      minutes: map['minutes'],
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'activityTypeId': activityTypeId,
      'date': date,
      'minutes': minutes,
    };
  }
}
