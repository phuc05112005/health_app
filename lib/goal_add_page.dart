import 'package:flutter/material.dart';
import 'package:health_app/body_metric.dart';
import 'package:health_app/body_metric_repository.dart';
import 'package:health_app/goal.dart';
import 'package:health_app/goal_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Đặt mục tiêu cân nặng (giảm hoặc tăng so với cân nặng mới nhất).
class GoalAddPage extends StatefulWidget {
  final String _title;
  const GoalAddPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _GoalAddPageState();
}

class _GoalAddPageState extends State<GoalAddPage> {
  final _targetController = TextEditingController();
  String? _profileId;
  BodyMetric? _latest;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  void _loadData() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    BodyMetric? latest = await BodyMetricRepository.getLatest(id!);
    if (!mounted) return;
    setState(() {
      _profileId = id;
      _latest = latest;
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
              Text(
                _latest == null
                    ? 'Cân nặng hiện tại: chưa có dữ liệu'
                    : 'Cân nặng hiện tại: ${_latest!.weight.toStringAsFixed(1)} kg',
              ),
              TextFormField(
                controller: _targetController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Cân nặng mục tiêu (kg)',
                ),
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
    if (_profileId == null || _latest == null) {
      _setError('Hãy nhập chỉ số cơ thể trước');
      return;
    }
    double? target = Helper.parseDouble(_targetController.text);
    if (target == null) {
      _setError('Vui lòng nhập số hợp lệ');
      return;
    }
    if (target < 5 || target > 300) {
      _setError('Cân nặng mục tiêu phải từ 5 đến 300 kg');
      return;
    }
    if (target == _latest!.weight) {
      _setError('Cân nặng mục tiêu trùng với cân nặng hiện tại');
      return;
    }
    int ret = await GoalRepository.set(
      Goal(
        profileId: _profileId!,
        startWeight: _latest!.weight,
        targetWeight: target,
        createdDate: Helper.today(),
      ),
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã đặt mục tiêu mới');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu thất bại');
    }
  }
}
