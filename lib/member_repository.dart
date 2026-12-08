import 'package:sqflite/sqflite.dart';
import 'package:health_app/db_helper.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/member.dart';

class MemberRepository {
  static Future<int> add(Member obj) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('member', obj.toMap());
  }

  static Future<int> addWithProfile(
    Member obj,
    String profileId,
    String name,
    int birthYear,
  ) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      int ret = await txn.insert('member', obj.toMap());
      await txn.insert('healthProfile', {
        'id': profileId,
        'memberId': obj.id,
        'name': name,
        'relationship': 'Bản thân',
        'birthYear': birthYear,
      });
      return ret;
    });
  }

  // Cập nhật họ, tên ở bảng member và đồng bộ họ tên, năm sinh sang bảng healthProfile.
  static Future<int> updateAccountInfo({
    required String memberId,
    required String profileId,
    required String surname,
    required String givenName,
    required int birthYear,
  }) async {
    Database db = await DbHelper.instance.database;
    String fullName = '$surname $givenName'.trim();
    return await db.transaction((txn) async {
      int ret = await txn.update(
        'member',
        {'surname': surname, 'givenName': givenName},
        where: 'id = ?',
        whereArgs: [memberId],
      );
      await txn.update(
        'healthProfile',
        {'name': fullName, 'birthYear': birthYear},
        where: 'id = ?',
        whereArgs: [profileId],
      );
      return ret;
    });
  }

  // Xóa tài khoản: xóa dữ liệu của từng hồ sơ, rồi các hồ sơ, cuối cùng mới xóa tài khoản.
  static Future<int> delete(String id) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      var profiles = await txn.query(
        'healthProfile',
        columns: ['id'],
        where: 'memberId = ?',
        whereArgs: [id],
      );
      for (var profile in profiles) {
        await HealthProfileRepository.deleteProfileData(
          txn,
          profile['id'] as String,
        );
      }
      await txn.delete('healthProfile', where: 'memberId = ?', whereArgs: [id]);
      return await txn.delete('member', where: 'id = ?', whereArgs: [id]);
    });
  }

  // Cập nhật mật khẩu (đã mã hóa BCrypt).
  static Future<int> updatePassword(String id, String hashedPassword) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'password': hashedPassword},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cập nhật hoặc xóa đường dẫn ảnh đại diện
  static Future<int> updateAvatar(String id, String? avatarPath) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'avatar': avatarPath},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Lưu mã OTP mới khi gửi lại mã hoặc yêu cầu quên mật khẩu
  static Future<int> updateOtp(String id, String? otp) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'otp': otp},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Kích hoạt tài khoản sau khi nhập đúng OTP
  static Future<int> verifyEmail(String id) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'isVerified': 1, 'otp': null},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Đặt lại mật khẩu mới sau khi xác thực OTP quên mật khẩu
  static Future<int> resetPassword(String id, String hashedPassword) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'member',
      {'password': hashedPassword, 'otp': null, 'isVerified': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<List<Member>> getMembers() async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id ORDER BY member.email";
    var data = await db.rawQuery(sql);
    return data.map(Member.fromMap).toList();
  }

  static Future<Member?> getMemberByEmail(String email) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id WHERE member.email = ?";
    var data = await db.rawQuery(sql, [email]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }

  static Future<Member?> getMemberById(String id) async {
    Database db = await DbHelper.instance.database;
    String sql =
        "SELECT member.*, role.name AS roleName FROM member JOIN role ON member.roleId = role.id WHERE member.id = ?";
    var data = await db.rawQuery(sql, [id]);
    if (data.isNotEmpty) {
      return Member.fromMap(data.first);
    }
    return null;
  }
}
