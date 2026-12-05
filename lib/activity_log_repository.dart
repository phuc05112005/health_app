import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/activity_log.dart';
import 'package:health_app/daily_stat.dart';
import 'package:health_app/db_helper.dart';

class ActivityLogRepository {
  static Future<int> add(ActivityLog obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('activityLog', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('activityLog', where: 'id = ?', whereArgs: [id]);
  }

  // JOIN để lấy tên loại và calo/phút. Mới nhất trước.
  static Future<List<ActivityLog>> getByProfile(String profileId) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT activityLog.*, activityType.name AS activityName,
             activityType.caloPerMinute AS caloPerMinute
      FROM activityLog JOIN activityType
        ON activityLog.activityTypeId = activityType.id
      WHERE activityLog.profileId = ?
      ORDER BY activityLog.date DESC, activityLog.id DESC
    """;
    var data = await db.rawQuery(sql, [profileId]);
    return data.map(ActivityLog.fromMap).toList();
  }

  // Số buổi tập trong một ngày (yyyy-MM-dd).
  static Future<int> countByDate(String profileId, String date) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM activityLog WHERE profileId = ? AND date = ?",
      [profileId, date],
    );
    return data.first['total'] as int;
  }

  // Thống kê theo từng ngày từ fromDate đến nay (chỉ ngày có dữ liệu).
  static Future<List<DailyStat>> getDailyStats(
    String profileId,
    String fromDate,
  ) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT activityLog.date AS date,
             COUNT(*) AS sessions,
             SUM(activityLog.minutes) AS minutes,
             SUM(activityLog.minutes * activityType.caloPerMinute) AS calories
      FROM activityLog JOIN activityType
        ON activityLog.activityTypeId = activityType.id
      WHERE activityLog.profileId = ? AND activityLog.date >= ?
      GROUP BY activityLog.date
      ORDER BY activityLog.date
    """;
    var data = await db.rawQuery(sql, [profileId, fromDate]);
    return data.map(DailyStat.fromMap).toList();
  }
}
