/// Thống kê một ngày: số buổi, tổng phút, tổng calo (kết quả GROUP BY).
class DailyStat {
  final String date; // yyyy-MM-dd
  final int sessions;
  final int minutes;
  final double calories;
  DailyStat({
    required this.date,
    required this.sessions,
    required this.minutes,
    required this.calories,
  });
  factory DailyStat.fromMap(Map<String, dynamic> map) {
    return DailyStat(
      date: map['date'],
      sessions: map['sessions'],
      minutes: map['minutes'],
      calories: (map['calories'] as num).toDouble(),
    );
  }
}
