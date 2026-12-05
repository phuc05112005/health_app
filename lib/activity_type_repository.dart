import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/db_helper.dart';

class ActivityTypeRepository {
  static const String _select = """
    SELECT activityType.*, category.name AS categoryName
    FROM activityType JOIN category ON activityType.categoryId = category.id
  """;

  static Future<int> add(ActivityType obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('activityType', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('activityType', where: 'id = ?', whereArgs: [id]);
  }

  // Đếm số chỗ đang dùng bài tập này (kế hoạch, nhật ký, lịch tập).
  static Future<int> countUsage(int id) async {
    Database db = await DbHelper.instance.database;
    int total = 0;
    for (String table in ['plan', 'activityLog', 'schedule']) {
      var data = await db.rawQuery(
        "SELECT COUNT(*) AS total FROM $table WHERE activityTypeId = ?",
        [id],
      );
      total += data.first['total'] as int;
    }
    return total;
  }

  static Future<List<ActivityType>> getActivityTypes() async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery("$_select ORDER BY activityType.id");
    return data.map(ActivityType.fromMap).toList();
  }

  static Future<List<ActivityType>> getActivityTypesByCategory(
    int categoryId,
  ) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "$_select WHERE activityType.categoryId = ? ORDER BY activityType.id",
      [categoryId],
    );
    return data.map(ActivityType.fromMap).toList();
  }

  static Future<ActivityType?> getActivityType(int id) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery("$_select WHERE activityType.id = ?", [id]);
    if (data.isNotEmpty) {
      return ActivityType.fromMap(data.first);
    }
    return null;
  }

  // Các bài tập cùng nhóm (trừ chính nó), dùng cho mục "liên quan".
  static Future<List<ActivityType>> getRelation(int id, int categoryId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "$_select WHERE activityType.categoryId = ? AND activityType.id <> ? ORDER BY activityType.id",
      [categoryId, id],
    );
    return data.map(ActivityType.fromMap).toList();
  }
}
