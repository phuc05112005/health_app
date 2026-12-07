/// Một dòng trong kế hoạch tập (giống Cart của Trek Bikes, minutes như quantity).
/// activityName và caloPerMinute chỉ có khi lấy bằng JOIN với activityType.
class Plan {
  final int? id;
  final String profileId;
  final int activityTypeId;
  final String? activityName;
  final double? caloPerMinute;
  final int minutes;
  Plan({
    this.id,
    required this.profileId,
    required this.activityTypeId,
    this.activityName,
    this.caloPerMinute,
    required this.minutes,
  });
  factory Plan.fromMap(Map<String, dynamic> map) {
    return Plan(
      id: map['id'],
      profileId: map['profileId'],
      activityTypeId: map['activityTypeId'],
      activityName: map.containsKey('activityName')
          ? map['activityName']
          : null,
      caloPerMinute: map.containsKey('caloPerMinute')
          ? (map['caloPerMinute'] as num).toDouble()
          : null,
      minutes: map['minutes'],
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'activityTypeId': activityTypeId,
      'minutes': minutes,
    };
  }
}
