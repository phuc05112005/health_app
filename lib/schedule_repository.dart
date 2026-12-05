import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/schedule.dart';

class ScheduleRepository {
  static const String _select = """
    SELECT schedule.*, activityType.name AS activityName,
           activityType.caloPerMinute AS caloPerMinute,
           status.name AS statusName
    FROM schedule
      JOIN activityType ON schedule.activityTypeId = activityType.id
      JOIN status ON schedule.statusId = status.id
  """;

  static Future<int> add(Schedule obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('schedule', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('schedule', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> updateStatus(int id, int statusId) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'schedule',
      {'statusId': statusId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Buổi chờ tập đứng trước, sau đó đến buổi đã xong / bỏ qua.
  static Future<List<Schedule>> getByProfile(String profileId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "$_select WHERE schedule.profileId = ? ORDER BY schedule.statusId, schedule.date, schedule.time",
      [profileId],
    );
    return data.map(Schedule.fromMap).toList();
  }

  // Các buổi còn chờ tập có ngày từ hôm nay trở về trước (dùng cho nhắc nhở).
  static Future<List<Schedule>> getPending(
    String profileId,
    String untilDate,
  ) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "$_select WHERE schedule.profileId = ? AND schedule.statusId = 1 AND schedule.date <= ? ORDER BY schedule.date, schedule.time",
      [profileId, untilDate],
    );
    return data.map(Schedule.fromMap).toList();
  }
}
