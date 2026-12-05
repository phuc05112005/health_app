import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/health_profile.dart';

class HealthProfileRepository {
  static Future<int> add(HealthProfile obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('healthProfile', obj.toMap());
  }

  // Chỉ sửa tên, quan hệ, năm sinh.
  static Future<int> update(HealthProfile obj) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'healthProfile',
      {
        'name': obj.name,
        'relationship': obj.relationship,
        'birthYear': obj.birthYear,
      },
      where: 'id = ?',
      whereArgs: [obj.id],
    );
  }

  // Xóa hồ sơ kèm toàn bộ dữ liệu sức khỏe của hồ sơ đó.
  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    for (String table in [
      'bodyMetric',
      'activityLog',
      'goal',
      'plan',
      'schedule',
    ]) {
      await db.delete(table, where: 'profileId = ?', whereArgs: [id]);
    }
    return await db.delete('healthProfile', where: 'id = ?', whereArgs: [id]);
  }

  // Hồ sơ cũ nhất (tạo lúc đăng ký) đứng đầu.
  static Future<List<HealthProfile>> getByMember(String memberId) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'healthProfile',
      where: 'memberId = ?',
      whereArgs: [memberId],
      orderBy: 'rowid',
    );
    return data.map(HealthProfile.fromMap).toList();
  }

  static Future<HealthProfile?> getFirstByMember(String memberId) async {
    var list = await getByMember(memberId);
    return list.isEmpty ? null : list.first;
  }

  static Future<HealthProfile?> getHealthProfile(String id) async {
    Database db = await DbHelper.instance.database;
    var data = await db.query(
      'healthProfile',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (data.isNotEmpty) {
      return HealthProfile.fromMap(data.first);
    }
    return null;
  }

  // Tổng quan cho admin: tất cả hồ sơ, kèm email chủ tài khoản và cân nặng, chiều cao mới nhất.
  static Future<List<HealthProfile>> getOverview() async {
    Database db = await DbHelper.instance.database;
    String sql = """
      SELECT healthProfile.*, member.email AS ownerEmail,
        (SELECT weight FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, id DESC LIMIT 1) AS weight,
        (SELECT height FROM bodyMetric WHERE bodyMetric.profileId = healthProfile.id
           ORDER BY date DESC, id DESC LIMIT 1) AS height
      FROM healthProfile JOIN member ON healthProfile.memberId = member.id
      ORDER BY member.email, healthProfile.rowid
    """;
    var data = await db.rawQuery(sql);
    return data.map(HealthProfile.fromMap).toList();
  }
}
