import 'dart:math';
import 'package:flutter/material.dart';

void showMessage(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

class Helper {
  static String randomString(int len) {
    Random rand = Random();
    String pattern = "1234567890qwertyuiopasdfghjklzxcvbnm";
    List<String> list = [];
    for (int i = 0; i < len; i++) {
      list.add(pattern[rand.nextInt(pattern.length)]);
    }
    return list.join();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// Đổi ngày sang chuỗi yyyy-MM-dd (dạng lưu trong database).
  static String dateToString(DateTime d) {
    return '${d.year}-${_two(d.month)}-${_two(d.day)}';
  }

  /// Ngày hôm nay, dạng yyyy-MM-dd.
  static String today() => dateToString(DateTime.now());

  /// Cộng (hoặc trừ nếu số âm) [days] ngày vào một ngày yyyy-MM-dd.
  static String addDays(String date, int days) {
    DateTime d = DateTime.parse(date);
    return dateToString(DateTime(d.year, d.month, d.day + days));
  }

  /// Ngày cách đây [days] ngày, dạng yyyy-MM-dd.
  static String daysAgo(int days) => addDays(today(), -days);

  /// [count] ngày tới, bắt đầu từ hôm nay.
  static List<String> nextDays(int count) {
    List<String> list = [];
    for (int i = 0; i < count; i++) {
      list.add(addDays(today(), i));
    }
    return list;
  }

  /// Giờ hiện tại, dạng HH:mm.
  static String nowTime() {
    DateTime n = DateTime.now();
    return '${_two(n.hour)}:${_two(n.minute)}';
  }

  /// Nhãn ngắn để hiển thị: "Hôm nay" hoặc "T6 04/12".
  static String dayLabel(String date) {
    if (date == today()) return 'Hôm nay';
    List<String> names = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    DateTime d = DateTime.parse(date);
    return '${names[d.weekday - 1]} ${date.substring(8, 10)}/${date.substring(5, 7)}';
  }

  /// Chuẩn hóa giờ nhập vào thành HH:mm. Sai định dạng thì trả null.
  static String? normalizeTime(String text) {
    List<String> parts = text.trim().split(':');
    if (parts.length != 2) return null;
    int? h = int.tryParse(parts[0]);
    int? m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return '${_two(h)}:${_two(m)}';
  }

  /// Đọc số thực từ ô nhập (chấp nhận dấu phẩy). Sai thì trả null.
  static double? parseDouble(String text) {
    return double.tryParse(text.trim().replaceAll(',', '.'));
  }

  /// Đọc số nguyên từ ô nhập. Sai thì trả null.
  static int? parseInt(String text) {
    return int.tryParse(text.trim());
  }

  /// Số tròn thì bỏ phần thập phân (4.0 -> 4), còn lại lấy 1 chữ số (1.5).
  static String number(double v) {
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  /// Biểu tượng theo nhóm bài tập.
  static IconData categoryIcon(int categoryId) {
    switch (categoryId) {
      case 1:
        return Icons.directions_run;
      case 2:
        return Icons.fitness_center;
      case 3:
        return Icons.self_improvement;
      default:
        return Icons.sports;
    }
  }
}
