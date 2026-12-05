import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/member.dart';

class MemberRepository {
  static Future<int> add(Member obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('member', obj.toMap());
  }

  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    // Xoá dữ liệu sức khỏe của từng hồ sơ, rồi xoá hồ sơ, cuối cùng mới xoá tài khoản.
    var profiles = await db.query(
      'healthProfile',
      where: 'memberId = ?',
      whereArgs: [id],
    );
    for (var profile in profiles) {
      for (String table in [
        'bodyMetric',
        'activityLog',
        'goal',
        'plan',
        'schedule',
      ]) {
        await db.delete(
          table,
          where: 'profileId = ?',
          whereArgs: [profile['id']],
        );
      }
    }
    await db.delete('healthProfile', where: 'memberId = ?', whereArgs: [id]);
    return await db.delete('member', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Member>> getMembers() async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id";
    List<Map<String, Object?>> data = await db.rawQuery(sql);
    return data.map(Member.fromMap).toList();
  }

  static Future<Member?> getMemberByEmail(String email) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id AND email = ?";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [email]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }

  static Future<Member?> getMemberById(String id) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id AND member.id = ?";
    List<Map<String, Object?>> data = await db.rawQuery(sql, [id]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }
}
