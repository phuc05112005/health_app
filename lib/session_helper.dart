import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/member.dart';

/// Lưu phiên đăng nhập: memberId, role và hồ sơ sức khỏe đang chọn (profileId).
class SessionHelper {
  static Future<bool> save(Member member) async {
    try {
      SharedPreferences shared = await SharedPreferences.getInstance();
      await shared.setString('memberId', member.id);
      await shared.setString('role', member.roleName!);
      await shared.setString('email', member.email);
      return true;
    } catch (ex) {
      debugPrint(ex.toString());
      return false;
    }
  }

  // Lưu hồ sơ sức khỏe đang xem (một tài khoản có thể có nhiều hồ sơ).
  static Future<bool> saveProfile(HealthProfile profile) async {
    try {
      SharedPreferences shared = await SharedPreferences.getInstance();
      await shared.setString('profileId', profile.id);
      await shared.setString('profileName', profile.name);
      return true;
    } catch (ex) {
      debugPrint(ex.toString());
      return false;
    }
  }

  static Future<String?> get profileId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('profileId');
  }

  static Future<String?> get profileName async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('profileName');
  }

  static Future<String?> get memberId async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('memberId');
  }

  static Future<String?> get role async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('role');
  }

  static Future<String?> get email async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    return shared.getString('email');
  }

  static Future<void> delete() async {
    SharedPreferences shared = await SharedPreferences.getInstance();
    await shared.clear();
  }

  /// Bảo vệ trang: chưa đăng nhập thì chuyển sang trang đăng nhập.
  /// Trả về true nếu đã đăng nhập.
  static Future<bool> requireLogin(BuildContext context) async {
    String? id = await memberId;
    String? pid = await profileId;
    if (id != null && pid != null) return true;
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
    return false;
  }

  /// Chỉ cho admin vào. Người khác bị đưa về trang trước.
  static Future<bool> requireAdmin(BuildContext context) async {
    if (!await requireLogin(context)) return false;
    if (await role == 'admin') return true;
    if (context.mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
    return false;
  }
}
