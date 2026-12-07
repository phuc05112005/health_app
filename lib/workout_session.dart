import 'package:health_app/helper.dart';

/// Một buổi tập (giống Invoice của Trek Bikes): gộp cả lịch hẹn lẫn nhật ký đã tập.
/// statusName, profileName, memberEmail, memberName chỉ có khi lấy bằng JOIN.
class WorkoutSession {
  final int? id;
  final String profileId;
  final String? profileName;
  final String? memberEmail;
  final String? memberName;
  final int statusId; // 1 Chờ tập, 2 Hoàn thành, 3 Bỏ qua
  final String? statusName;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm
  final int totalMinutes;
  final double totalCalories;
  final String? note;
  WorkoutSession({
    this.id,
    required this.profileId,
    this.profileName,
    this.memberEmail,
    this.memberName,
    required this.statusId,
    this.statusName,
    required this.date,
    required this.time,
    required this.totalMinutes,
    required this.totalCalories,
    this.note,
  });

  /// Buổi còn "Chờ tập" mà đã qua ngày/giờ hẹn.
  bool get isOverdue => statusId == 1 && Helper.isPast(date, time);

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    return WorkoutSession(
      id: map['id'],
      profileId: map['profileId'],
      profileName: map.containsKey('profileName') ? map['profileName'] : null,
      memberEmail: map.containsKey('memberEmail') ? map['memberEmail'] : null,
      memberName: map.containsKey('memberName') ? map['memberName'] : null,
      statusId: map['statusId'],
      statusName: map.containsKey('statusName') ? map['statusName'] : null,
      date: map['date'],
      time: map['time'],
      totalMinutes: map['totalMinutes'],
      totalCalories: (map['totalCalories'] as num).toDouble(),
      note: map['note'],
    );
  }
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'profileId': profileId,
      'statusId': statusId,
      'date': date,
      'time': time,
      'totalMinutes': totalMinutes,
      'totalCalories': totalCalories,
      'note': note,
    };
  }
}
