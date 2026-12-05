import 'package:flutter/material.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/session_helper.dart';

/// Tổng quan sức khỏe của mọi hồ sơ (chỉ admin).
class HealthOverviewPage extends StatefulWidget {
  final String _title;
  const HealthOverviewPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HealthOverviewPageState();
}

class _HealthOverviewPageState extends State<HealthOverviewPage> {
  List<HealthProfile> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    // Chỉ admin được xem tổng quan
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await HealthProfileRepository.getOverview();
    if (!mounted) return;
    setState(() {
      _items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Tài khoản')),
              DataColumn(label: Text('Hồ sơ')),
              DataColumn(label: Text('Quan hệ')),
              DataColumn(label: Text('Tuổi')),
              DataColumn(label: Text('Cân nặng')),
              DataColumn(label: Text('BMI')),
            ],
            rows: _items.map((item) {
              String weightText = 'Chưa có';
              String bmiText = 'Chưa có';
              if (item.weight != null && item.height != null) {
                double bmi = HealthCalc.bmi(item.weight!, item.height!);
                weightText = '${item.weight!.toStringAsFixed(1)} kg';
                bmiText = '${bmi.toStringAsFixed(1)} (${HealthCalc.bmiLabel(bmi)})';
              }
              return DataRow(
                cells: [
                  DataCell(Text(item.ownerEmail ?? '')),
                  DataCell(Text(item.name)),
                  DataCell(Text(item.relationship)),
                  DataCell(Text('${item.age}')),
                  DataCell(Text(weightText)),
                  DataCell(Text(bmiText)),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
