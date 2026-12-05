/// Một buổi tập đã lên lịch.
/// activityName, caloPerMinute, statusName chỉ có khi lấy bằng JOIN.
class Schedule {
  final int? id;
  final String profileId;
  final int activityTypeId;
  final String? activityName;
  final double? caloPerMinute;
  final int statusId;
  final String? statusName;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm
  final int minutes;
  Schedule({
    this.id,
    required this.profileId,
    required this.activityTypeId,
    this.activityName,
    this.caloPerMinute,
    required this.statusId,
    this.statusName,
    required this.date,
    required this.time,
    required this.minutes,
  });
  factory Schedule.fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'],
      profileId: map['profileId'],
      activityTypeId: map['activityTypeId'],
      activityName: map.containsKey('activityName') ? map['activityName'] : null,
      caloPerMinute: map.containsKey('caloPerMinute')
          ? (map['caloPerMinute'] as num).toDouble()
          : null,
      statusId: map['statusId'],
      statusName: map.containsKey('statusName') ? map['statusName'] : null,
      date: map['date'],
      time: map['time'],
      minutes: map['minutes'],
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'activityTypeId': activityTypeId,
      'statusId': statusId,
      'date': date,
      'time': time,
      'minutes': minutes,
    };
  }
}
