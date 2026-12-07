import 'package:sqflite/sqflite.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/db_helper.dart';

class BodyMetricRepository {
  static Future<int> add(BodyMetric obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('bodyMetric', obj.toMap());
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('bodyMetric', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> countByProfile(String profileId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM bodyMetric WHERE profileId = ?",
      [profileId],
    );
    return data.first['total'] as int;
  }

  // Mới nhất trước. Mỗi hồ sơ chỉ lấy dữ liệu của mình.
  static Future<List<BodyMetric>> getByProfile(String profileId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'bodyMetric',
      where: 'profileId = ?',
      whereArgs: [profileId],
      orderBy: 'date DESC, time DESC, id DESC',
    );
    return data.map(BodyMetric.fromMap).toList();
  }

  static Future<BodyMetric?> getLatest(String profileId) async {
    var list = await getByProfile(profileId);
    return list.isEmpty ? null : list.first;
  }
}
