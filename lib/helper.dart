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

  /// Đổi giờ sang chuỗi HH:mm (dạng lưu trong database).
  static String timeToString(TimeOfDay t) {
    return '${_two(t.hour)}:${_two(t.minute)}';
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

  /// Giờ hiện tại, dạng HH:mm.
  static String nowTime() {
    DateTime n = DateTime.now();
    return '${_two(n.hour)}:${_two(n.minute)}';
  }

  /// Ngày giờ (yyyy-MM-dd, HH:mm) đã qua so với hiện tại chưa.
  static bool isPast(String date, String time) {
    return '$date $time'.compareTo('${today()} ${nowTime()}') < 0;
  }

  /// Ngày giờ (yyyy-MM-dd, HH:mm) còn ở tương lai so với hiện tại.
  static bool isFuture(String date, String time) {
    return '$date $time'.compareTo('${today()} ${nowTime()}') > 0;
  }

  /// Số ngày từ [date] (yyyy-MM-dd) đến hôm nay.
  static int daysSince(String date) {
    DateTime a = DateTime.parse(date);
    DateTime b = DateTime.parse(today());
    return b.difference(a).inDays;
  }

  /// Hiển thị ngày dạng dd/MM/yyyy.
  static String displayDate(String date) {
    return '${date.substring(8, 10)}/${date.substring(5, 7)}/${date.substring(0, 4)}';
  }

  /// Hiển thị ngày dạng dd/MM.
  static String shortDate(String date) {
    return '${date.substring(8, 10)}/${date.substring(5, 7)}';
  }

  /// Nhãn ngắn để hiển thị: "Hôm nay" hoặc "T6 04/12".
  static String dayLabel(String date) {
    if (date == today()) return 'Hôm nay';
    List<String> names = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    DateTime d = DateTime.parse(date);
    return '${names[d.weekday - 1]} ${shortDate(date)}';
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

  /// Các mẫu cho LIKE '%từ khóa%'. SQLite chỉ không phân biệt hoa thường với
  /// chữ ASCII, nên thêm mẫu viết hoa chữ đầu để "đi bộ" vẫn tìm ra "Đi bộ".
  static List<String> likePatterns(String keyword) {
    String kw = keyword.trim();
    String cap = kw.isEmpty ? kw : kw[0].toUpperCase() + kw.substring(1);
    if (cap == kw) return ['%$kw%'];
    return ['%$kw%', '%$cap%'];
  }

  /// Biểu tượng theo nhóm bài tập. Nhóm mới thêm sẽ dùng biểu tượng mặc định.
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

  /// Màu theo trạng thái buổi tập.
  static Color statusColor(int statusId) {
    switch (statusId) {
      case 1:
        return Colors.orange;
      case 2:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
