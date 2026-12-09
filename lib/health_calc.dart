class HealthCalc {
  /// BMI = cân nặng (kg) / (chiều cao (m))^2
  static double bmi(double weightKg, double heightCm) {
    if (heightCm <= 0) {
      throw ArgumentError('Chiều cao phải lớn hơn 0');
    }
    double m = heightCm / 100;
    return weightKg / (m * m);
  }

  static String bmiLabel(double bmi) {
    if (bmi < 18.5) return 'Thiếu cân';
    if (bmi < 23) return 'Bình thường';
    if (bmi < 25) return 'Thừa cân';
    return 'Béo phì';
  }

  static double calories(int minutes, double caloPerMinute) {
    return minutes * caloPerMinute;
  }

  static double goalProgress(double start, double target, double current) {
    if (start == target) return 1.0;
    double value = (start - current) / (start - target);
    if (value <= 0) return 0.0;
    if (value > 1) return 1.0;
    return value;
  }
}
