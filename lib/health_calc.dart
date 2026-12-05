/// Các hàm tính toán thuần (không dùng database) để dễ kiểm tra.
class HealthCalc {
  /// BMI = cân nặng (kg) / (chiều cao (m))^2
  static double bmi(double weightKg, double heightCm) {
    if (heightCm <= 0) {
      throw ArgumentError('Chiều cao phải lớn hơn 0');
    }
    double m = heightCm / 100;
    return weightKg / (m * m);
  }

  /// Phân loại BMI theo mốc phổ biến (dành cho người lớn).
  static String bmiLabel(double bmi) {
    if (bmi < 18.5) return 'Thiếu cân';
    if (bmi < 25) return 'Bình thường';
    if (bmi < 30) return 'Thừa cân';
    return 'Béo phì';
  }

  /// Calo tiêu hao = số phút x calo mỗi phút
  static double calories(int minutes, double caloPerMinute) {
    return minutes * caloPerMinute;
  }

  /// Tiến độ mục tiêu từ 0.0 đến 1.0 (dùng được cho cả giảm và tăng cân).
  static double goalProgress(double start, double target, double current) {
    if (start == target) return 1.0;
    double value = (start - current) / (start - target);
    if (value < 0) return 0.0;
    if (value > 1) return 1.0;
    return value;
  }
}
