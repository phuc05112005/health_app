import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/plan.dart';

class PlanRepository {
  // Bài tập đã có trong kế hoạch thì cộng thêm phút (tối đa 600), chưa có thì thêm dòng mới.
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
        {'minutes': min(old + obj.minutes, 600)},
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

  // Xóa toàn bộ kế hoạch của hồ sơ.
  static Future<int> clear(String profileId) async {
    Database db = await DbHelper.instance.database;
    return await db.delete(
      'plan',
      where: 'profileId = ?',
      whereArgs: [profileId],
    );
  }

  // Số bài tập đang có trong kế hoạch (hiển thị trên Badge ở trang chủ).
  static Future<int> countByProfile(String profileId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM plan WHERE profileId = ?",
      [profileId],
    );
    return data.first['total'] as int;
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
