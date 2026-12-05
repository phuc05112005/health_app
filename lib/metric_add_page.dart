import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Thêm chỉ số: chỉ cần cân nặng và chiều cao, lưu cho ngày hôm nay.
class MetricAddPage extends StatefulWidget {
  final String _title;
  const MetricAddPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _MetricAddPageState();
}

class _MetricAddPageState extends State<MetricAddPage> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String? _profileId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    // Chiều cao ít thay đổi nên điền sẵn từ lần đo gần nhất
    BodyMetric? latest = await BodyMetricRepository.getLatest(id!);
    if (!mounted) return;
    setState(() {
      _profileId = id;
      if (latest != null) {
        _heightController.text = Helper.number(latest.height);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Cân nặng (kg)'),
              ),
              TextFormField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Chiều cao (cm)'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _onCancel,
                    label: Text('Hủy'),
                    icon: Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _onSave,
                    label: Text('Lưu'),
                    icon: Icon(Icons.save),
                  ),
                ],
              ),
              if (_error != null) Text(_error!),
            ],
          ),
        ),
      ),
    );
  }

  void _setError(String msg) {
    setState(() {
      _error = msg;
    });
  }

  void _onCancel() {
    Navigator.pop(context, false);
  }

  void _onSave() async {
    if (_profileId == null) return;
    double? w = Helper.parseDouble(_weightController.text);
    double? h = Helper.parseDouble(_heightController.text);
    if (w == null || h == null) {
      _setError('Vui lòng nhập số hợp lệ ở cả hai ô');
      return;
    }
    if (w < 5 || w > 300) {
      _setError('Cân nặng phải từ 5 đến 300 kg');
      return;
    }
    if (h < 40 || h > 250) {
      _setError('Chiều cao phải từ 40 đến 250 cm');
      return;
    }
    int ret = await BodyMetricRepository.add(
      BodyMetric(
        profileId: _profileId!,
        date: Helper.today(),
        weight: w,
        height: h,
      ),
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã lưu chỉ số');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu thất bại');
    }
  }
}
