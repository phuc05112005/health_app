import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/goal_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

class MetricPage extends StatefulWidget {
  final String _title;
  const MetricPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MetricPageState();
}

class _MetricPageState extends State<MetricPage> {
  String? _profileId;
  String? _profileName;
  List<BodyMetric> _items = [];
  int? _age;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  void _loadMetrics() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var data = await BodyMetricRepository.getByProfile(id!);
    // Lấy tuổi của hồ sơ để cảnh báo khi là trẻ em
    HealthProfile? profile = await HealthProfileRepository.getHealthProfile(id);
    if (!mounted) return;
    setState(() {
      _profileId = id;
      _profileName = name;
      _items = data;
      _age = profile?.age;
    });
  }

  String _heartRateLabel(int hr) {
    if (hr < 60) return 'Chậm';
    if (hr <= 100) return 'Bình thường';
    return 'Nhanh';
  }

  String _bpLabel(int sys, int dia) {
    if (sys < 90 || dia < 60) return 'Thấp';
    if (sys < 120 && dia < 80) return 'Bình thường';
    if (sys < 140 && dia < 90) return 'Tiền tăng huyết áp';
    return 'Cao';
  }

  @override
  Widget build(BuildContext context) {
    bool isChild = _age != null && _age! < 18;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} ($_profileName)',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: _onAdd,
              label: const Text('Thêm chỉ số'),
              icon: const Icon(Icons.add),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              isChild
                  ? 'Hồ sơ này dưới 18 tuổi: cách phân loại BMI dành cho người lớn, chỉ mang tính tham khảo.'
                  : 'Các phân loại chỉ số chỉ mang tính tham khảo, không thay thế tư vấn của bác sĩ.',
            ),
          ),
          Expanded(
            child: _items.isEmpty
                ? const Center(child: Text('Chưa có dữ liệu'))
                : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      BodyMetric item = _items[index];
                      double bmi = HealthCalc.bmi(item.weight, item.height);
                      List<String> lines = [
                        isChild
                            ? 'BMI ${bmi.toStringAsFixed(1)} (tham khảo, hồ sơ dưới 18 tuổi)'
                            : 'BMI ${bmi.toStringAsFixed(1)} (${HealthCalc.bmiLabel(bmi)})',
                      ];

                      List<String> vitals = [];
                      if (item.heartRate != null) {
                        vitals.add(
                          'Nhịp tim: ${item.heartRate} bpm (${_heartRateLabel(item.heartRate!)})',
                        );
                      }
                      if (item.systolic != null && item.diastolic != null) {
                        vitals.add(
                          'Huyết áp: ${item.systolic}/${item.diastolic} mmHg (${_bpLabel(item.systolic!, item.diastolic!)})',
                        );
                      }
                      if (vitals.isNotEmpty) {
                        lines.add(vitals.join(' • '));
                      }
                      if (item.note != null && item.note!.isNotEmpty) {
                        lines.add('Ghi chú: ${item.note}');
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          title: Text(
                            '${Helper.displayDate(item.date)} ${item.time}: ${item.weight.toStringAsFixed(1)} kg • ${item.height.toStringAsFixed(0)} cm',
                          ),
                          subtitle: Text(lines.join('\n')),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _onDelete(item),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _onAdd() async {
    var result = await Navigator.pushNamed(context, '/metric_add');
    if (result == true) {
      _loadMetrics();
    }
  }

  void _onDelete(BodyMetric item) async {
    // Chặn xóa mốc cuối cùng khi hồ sơ đang có mục tiêu (mục tiêu cần cân nặng hiện tại)
    int count = await BodyMetricRepository.countByProfile(_profileId!);
    var goal = await GoalRepository.getLatest(_profileId!);
    if (!mounted) return;
    if (count <= 1 && goal != null) {
      showMessage(
        context,
        'Không thể xóa mốc cân nặng cuối cùng khi hồ sơ đang có mục tiêu',
      );
      return;
    }
    int ret = await BodyMetricRepository.delete(item.id!);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadMetrics();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
