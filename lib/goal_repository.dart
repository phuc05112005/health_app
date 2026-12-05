import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/goal.dart';

class GoalRepository {
  // Thêm mục tiêu mới (mục tiêu mới nhất là mục tiêu hiện tại).
  static Future<int> set(Goal obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('goal', obj.toMap());
  }

  static Future<Goal?> getLatest(String profileId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'goal',
      where: 'profileId = ?',
      whereArgs: [profileId],
      orderBy: 'id DESC',
      limit: 1,
    );
    return data.isEmpty ? null : Goal.fromMap(data.first);
  }
}
