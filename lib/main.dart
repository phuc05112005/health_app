import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:health_app/activity_type_add_page.dart';
import 'package:health_app/activity_type_page.dart';
import 'package:health_app/admin_session_page.dart';
import 'package:health_app/category_add_page.dart';
import 'package:health_app/category_page.dart';
import 'package:health_app/details_page.dart';
import 'package:health_app/forgot_password_page.dart';
import 'package:health_app/goal_add_page.dart';
import 'package:health_app/goal_page.dart';
import 'package:health_app/health_overview_page.dart';
import 'package:health_app/health_profile_add_page.dart';
import 'package:health_app/health_profile_page.dart';
import 'package:health_app/home_page.dart';
import 'package:health_app/login_page.dart';
import 'package:health_app/member_page.dart';
import 'package:health_app/metric_add_page.dart';
import 'package:health_app/metric_page.dart';
import 'package:health_app/plan_page.dart';
import 'package:health_app/profile_page.dart';
import 'package:health_app/register_page.dart';
import 'package:health_app/role_page.dart';
import 'package:health_app/session_details_page.dart';
import 'package:health_app/session_page.dart';
import 'package:health_app/stats_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Health App',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      initialRoute: '/',
      routes: {
        "/": (context) => HomePage(title: 'Quản lý sức khỏe'),
        "/login": (context) => LoginPage(title: 'Đăng nhập'),
        "/register": (context) => RegisterPage(title: 'Đăng ký'),
        "/forgot_password": (context) =>
            ForgotPasswordPage(title: 'Quên mật khẩu'),
        "/profile": (context) => ProfilePage(title: 'Tài khoản'),
        "/details": (context) => DetailsPage(title: 'Chi tiết bài tập'),
        "/plan": (context) => PlanPage(title: 'Kế hoạch tập'),
        "/sessions": (context) => SessionPage(title: 'Lịch tập'),
        "/session_details": (context) =>
            SessionDetailsPage(title: 'Chi tiết lịch tập'),
        "/metrics": (context) => MetricPage(title: 'Chỉ số cơ thể'),
        "/metric_add": (context) => MetricAddPage(title: 'Thêm chỉ số'),
        "/goal": (context) => GoalPage(title: 'Mục tiêu'),
        "/goal_add": (context) => GoalAddPage(title: 'Đặt mục tiêu'),
        "/stats": (context) => StatsPage(title: 'Thống kê'),
        "/health_profile": (context) =>
            HealthProfilePage(title: 'Hồ sơ người thân'),
        "/health_profile_add": (context) =>
            HealthProfileAddPage(title: 'Thêm người thân'),
        // Khu vực Admin
        "/member": (context) => MemberPage(title: 'Thành viên'),
        "/role": (context) => RolePage(title: 'Vai trò'),
        "/category": (context) => CategoryPage(title: 'Quản lý danh mục'),
        "/category_add": (context) => CategoryAddPage(title: 'Thêm danh mục'),
        "/activity_type": (context) =>
            ActivityTypePage(title: 'Quản lý bài tập'),
        "/activity_type_add": (context) =>
            ActivityTypeAddPage(title: 'Thêm bài tập'),
        "/admin_sessions": (context) =>
            AdminSessionPage(title: 'Lịch tập thành viên'),
        "/health_overview": (context) =>
            HealthOverviewPage(title: 'Sức khỏe thành viên'),
      },
    );
  }
}
