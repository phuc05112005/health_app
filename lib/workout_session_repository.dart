import 'package:sqflite/sqflite.dart';
import 'package:health_app/daily_stat.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/workout_session.dart';

class WorkoutSessionRepository {
  static const String _select = """
    SELECT workoutSession.*, status.name AS statusName,
           healthProfile.name AS profileName,
           member.email AS memberEmail,
           member.givenName || ' ' || member.surname AS memberName
    FROM workoutSession
      JOIN status ON workoutSession.statusId = status.id
      JOIN healthProfile ON workoutSession.profileId = healthProfile.id
      JOIN member ON healthProfile.memberId = member.id
  """;

  // Chốt buổi tập (giống Checkout của Trek Bikes): chuyển toàn bộ plan của hồ sơ
  // thành 1 workoutSession + các workoutSessionDetail, rồi xóa trống plan.
  // Trả về id buổi tập mới, 0 nếu kế hoạch đang trống.
  static Future<int> checkout({
    required String profileId,
    required int statusId,
    required String date,
    required String time,
    String? note,
  }) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      var plans = await txn.rawQuery(
        """
        SELECT plan.activityTypeId, plan.minutes, activityType.caloPerMinute
        FROM plan JOIN activityType ON plan.activityTypeId = activityType.id
        WHERE plan.profileId = ?
        ORDER BY plan.id
        """,
        [profileId],
      );
      if (plans.isEmpty) return 0;
      int totalMinutes = 0;
      double totalCalories = 0;
      for (var row in plans) {
        int minutes = row['minutes'] as int;
        double calo = (row['caloPerMinute'] as num).toDouble();
        totalMinutes += minutes;
        totalCalories += minutes * calo;
      }
      int sessionId = await txn.insert('workoutSession', {
        'profileId': profileId,
        'statusId': statusId,
        'date': date,
        'time': time,
        'totalMinutes': totalMinutes,
        'totalCalories': totalCalories,
        'note': note,
      });
      for (var row in plans) {
        int minutes = row['minutes'] as int;
        double calo = (row['caloPerMinute'] as num).toDouble();
        await txn.insert('workoutSessionDetail', {
          'sessionId': sessionId,
          'activityTypeId': row['activityTypeId'],
          'minutes': minutes,
          'calories': minutes * calo,
        });
      }
      await txn.delete('plan', where: 'profileId = ?', whereArgs: [profileId]);
      return sessionId;
    });
  }

  static Future<int> updateStatus(int id, int statusId) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'workoutSession',
      {'statusId': statusId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<WorkoutSession?> getSession(int id) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery("$_select WHERE workoutSession.id = ?", [id]);
    if (data.isNotEmpty) return WorkoutSession.fromMap(data.first);
    return null;
  }

  // Buổi tập của một hồ sơ, mới nhất trước. statusId = null là lấy tất cả.
  static Future<List<WorkoutSession>> getByProfile(
    String profileId, {
    int? statusId,
  }) async {
    Database db = await DbHelper.instance.database;
    String where = "workoutSession.profileId = ?";
    List<Object?> args = [profileId];
    if (statusId != null) {
      where += " AND workoutSession.statusId = ?";
      args.add(statusId);
    }
    var data = await db.rawQuery(
      "$_select WHERE $where ORDER BY workoutSession.date DESC, workoutSession.time DESC, workoutSession.id DESC",
      args,
    );
    return data.map(WorkoutSession.fromMap).toList();
  }

  // Dùng cho Admin: tất cả buổi tập của mọi hồ sơ/thành viên.
  // keyword tìm theo tên hồ sơ, tên hoặc email thành viên; date lọc theo ngày (yyyy-MM-dd).
  static Future<List<WorkoutSession>> getAll({
    String keyword = '',
    String? date,
  }) async {
    Database db = await DbHelper.instance.database;
    List<String> conditions = [];
    List<Object?> args = [];
    if (keyword.trim().isNotEmpty) {
      List<String> patterns = Helper.likePatterns(keyword);
      List<String> parts = [];
      for (String column in [
        'healthProfile.name',
        "(member.givenName || ' ' || member.surname)",
        'member.email',
      ]) {
        for (String pattern in patterns) {
          parts.add('$column LIKE ?');
          args.add(pattern);
        }
      }
      conditions.add('(${parts.join(' OR ')})');
    }
    if (date != null) {
      conditions.add('workoutSession.date = ?');
      args.add(date);
    }
    String where = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';
    var data = await db.rawQuery(
      "$_select $where ORDER BY workoutSession.date DESC, workoutSession.time DESC, workoutSession.id DESC",
      args,
    );
    return data.map(WorkoutSession.fromMap).toList();
  }

  // Các buổi "Chờ tập" có ngày từ hôm nay trở về trước (dùng cho nhắc nhở).
  static Future<List<WorkoutSession>> getPending(
    String profileId,
    String untilDate,
  ) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "$_select WHERE workoutSession.profileId = ? AND workoutSession.statusId = 1 AND workoutSession.date <= ? ORDER BY workoutSession.date, workoutSession.time",
      [profileId, untilDate],
    );
    return data.map(WorkoutSession.fromMap).toList();
  }

  // Số buổi tập của một ngày theo trạng thái.
  static Future<int> countByDateAndStatus(
    String profileId,
    String date,
    int statusId,
  ) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM workoutSession WHERE profileId = ? AND date = ? AND statusId = ?",
      [profileId, date, statusId],
    );
    return data.first['total'] as int;
  }

  // Thống kê từng ngày (chỉ buổi "Hoàn thành") từ fromDate đến toDate, chỉ ngày có dữ liệu.
  static Future<List<DailyStat>> getDailyStats(
    String profileId,
    String fromDate,
    String toDate,
  ) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT date,
             COUNT(*) AS sessions,
             SUM(totalMinutes) AS minutes,
             SUM(totalCalories) AS calories
      FROM workoutSession
      WHERE profileId = ? AND statusId = 2 AND date >= ? AND date <= ?
      GROUP BY date
      ORDER BY date
    """;
    var data = await db.rawQuery(sql, [profileId, fromDate, toDate]);
    return data.map(DailyStat.fromMap).toList();
  }
}
