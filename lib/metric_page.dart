import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Chỉ số cơ thể: cân nặng, chiều cao và BMI. Thêm chỉ số ở trang /metric_add.
class MetricPage extends StatefulWidget {
  final String _title;
  const MetricPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MetricPageState();
}

class _MetricPageState extends State<MetricPage> {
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
      _profileName = name;
      _items = data;
      _age = profile?.age;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isChild = _age != null && _age! < 18;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} (${_profileName})',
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
                  : 'Phân loại BMI chỉ mang tính tham khảo, không thay thế tư vấn của bác sĩ.',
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
                      return ListTile(
                        title: Text(
                          '${item.date}: ${item.weight.toStringAsFixed(1)} kg • ${item.height.toStringAsFixed(0)} cm',
                        ),
                        subtitle: Text(
                          'BMI ${bmi.toStringAsFixed(1)} (${HealthCalc.bmiLabel(bmi)})',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _onDelete(item.id!),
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

  void _onDelete(int id) async {
    int ret = await BodyMetricRepository.delete(id);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadMetrics();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
