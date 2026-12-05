import 'package:flutter_test/flutter_test.dart';
import 'package:health_app/health_calc.dart';

void main() {
  test('bmi tính đúng', () {
    expect(HealthCalc.bmi(70, 175), closeTo(22.86, 0.01));
  });

  test('bmi với chiều cao 0 ném lỗi', () {
    expect(() => HealthCalc.bmi(70, 0), throwsArgumentError);
  });

  test('bmiLabel đúng các mốc', () {
    expect(HealthCalc.bmiLabel(18.4), 'Thiếu cân');
    expect(HealthCalc.bmiLabel(24.9), 'Bình thường');
    expect(HealthCalc.bmiLabel(25), 'Thừa cân');
    expect(HealthCalc.bmiLabel(30), 'Béo phì');
  });

  test('calories = phút x calo/phút', () {
    expect(HealthCalc.calories(30, 8.0), 240);
  });

  test('goalProgress giảm cân và tăng cân', () {
    expect(HealthCalc.goalProgress(80, 70, 75), 0.5);
    expect(HealthCalc.goalProgress(60, 70, 65), 0.5);
  });

  test('goalProgress luôn nằm trong 0..1', () {
    expect(HealthCalc.goalProgress(80, 70, 85), 0);
    expect(HealthCalc.goalProgress(80, 70, 65), 1);
    expect(HealthCalc.goalProgress(70, 70, 70), 1);
  });
}
