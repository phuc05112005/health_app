import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/plan.dart';

class PlanRepository {
  // Bài tập đã có trong kế hoạch thì cộng thêm phút, chưa có thì thêm dòng mới.
  static Future<int> add(Plan obj) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'plan',
      where: 'profileId = ? AND activityTypeId = ?',
      whereArgs: [obj.profileId, obj.activityTypeId],
    );
    if (data.isNotEmpty) {
      int old = data.first['minutes'] as int;
      return await db.update(
        'plan',
        {'minutes': old + obj.minutes},
        where: 'id = ?',
        whereArgs: [data.first['id']],
      );
    }
    return await db.insert('plan', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('plan', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> updateMinutes(int id, int minutes) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'plan',
      {'minutes': minutes},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Xóa toàn bộ kế hoạch của hồ sơ (sau khi ghi nhật ký).
  static Future<int> clear(String profileId) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('plan', where: 'profileId = ?', whereArgs: [profileId]);
  }

  static Future<List<Plan>> getPlans(String profileId) async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT plan.*, activityType.name AS activityName,
             activityType.caloPerMinute AS caloPerMinute
      FROM plan JOIN activityType ON plan.activityTypeId = activityType.id
      WHERE plan.profileId = ?
      ORDER BY plan.id
    """;
    var data = await db.rawQuery(sql, [profileId]);
    return data.map(Plan.fromMap).toList();
  }
}
