import 'package:flutter/material.dart';
import 'package:health_app/health_calc.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/session_helper.dart';

/// Tổng quan sức khỏe của mọi hồ sơ (chỉ admin): tìm kiếm, lọc quan hệ và xem đầy đủ chỉ số.
class HealthOverviewPage extends StatefulWidget {
  final String _title;
  const HealthOverviewPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HealthOverviewPageState();
}

class _HealthOverviewPageState extends State<HealthOverviewPage> {
  final TextEditingController _searchController = TextEditingController();
  List<HealthProfile> _allItems = [];
  String? _selectedRelation;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadItems() async {
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await HealthProfileRepository.getOverview();
    if (!mounted) return;
    setState(() {
      _allItems = data;
    });
  }

  List<String> get _relationships {
    final set = <String>{};
    for (var item in _allItems) {
      set.add(item.relationship);
    }
    return set.toList();
  }

  List<HealthProfile> get _filteredItems {
    String kw = _searchController.text.trim().toLowerCase();
    return _allItems.where((item) {
      if (_selectedRelation != null && item.relationship != _selectedRelation) {
        return false;
      }
      if (kw.isNotEmpty) {
        String name = item.name.toLowerCase();
        String ownerName = (item.ownerName ?? '').toLowerCase();
        String ownerEmail = (item.ownerEmail ?? '').toLowerCase();
        if (!name.contains(kw) &&
            !ownerName.contains(kw) &&
            !ownerEmail.contains(kw)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tìm theo tên hồ sơ, chủ tài khoản hoặc email',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          if (_relationships.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Tất cả'),
                      selected: _selectedRelation == null,
                      onSelected: (_) =>
                          setState(() => _selectedRelation = null),
                    ),
                  ),
                  ..._relationships.map((rel) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(rel),
                        selected: _selectedRelation == rel,
                        onSelected: (_) => setState(() {
                          _selectedRelation = _selectedRelation == rel
                              ? null
                              : rel;
                        }),
                      ),
                    );
                  }),
                ],
              ),
            ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Không có dữ liệu phù hợp'))
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        dataRowMinHeight: 52,
                        dataRowMaxHeight: 68,
                        columns: const [
                          DataColumn(label: Text('Chủ tài khoản')),
                          DataColumn(label: Text('Hồ sơ')),
                          DataColumn(label: Text('Quan hệ')),
                          DataColumn(label: Text('Tuổi')),
                          DataColumn(label: Text('Cân nặng')),
                          DataColumn(label: Text('Chiều cao')),
                          DataColumn(label: Text('BMI')),
                          DataColumn(label: Text('Nhịp tim')),
                          DataColumn(label: Text('Huyết áp')),
                          DataColumn(label: Text('Ghi chú')),
                        ],
                        rows: items.map((item) {
                          String weightText = 'Chưa có';
                          String heightText = 'Chưa có';
                          String bmiText = 'Chưa có';
                          if (item.weight != null && item.height != null) {
                            double bmi = HealthCalc.bmi(
                              item.weight!,
                              item.height!,
                            );
                            weightText =
                                '${item.weight!.toStringAsFixed(1)} kg';
                            heightText =
                                '${item.height!.toStringAsFixed(0)} cm';
                            bmiText =
                                '${bmi.toStringAsFixed(1)} (${HealthCalc.bmiLabel(bmi)})';
                          }

                          String ownerDisplay = item.ownerName ?? '';
                          String relationDisplay =
                              item.relationship == 'Bản thân'
                              ? 'Bản thân'
                              : '${item.relationship} của ${ownerDisplay.isNotEmpty ? ownerDisplay : (item.ownerEmail ?? '')}';

                          String hrText = item.heartRate != null
                              ? '${item.heartRate} bpm'
                              : '—';
                          String bpText =
                              (item.systolic != null && item.diastolic != null)
                              ? '${item.systolic}/${item.diastolic} mmHg'
                              : '—';
                          String noteText =
                              (item.note != null &&
                                  item.note!.trim().isNotEmpty)
                              ? item.note!
                              : '—';

                          return DataRow(
                            cells: [
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (ownerDisplay.isNotEmpty)
                                      Text(
                                        ownerDisplay,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    Text(
                                      item.ownerEmail ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              DataCell(Text(item.name)),
                              DataCell(Text(relationDisplay)),
                              DataCell(Text('${item.age}')),
                              DataCell(Text(weightText)),
                              DataCell(Text(heightText)),
                              DataCell(Text(bmiText)),
                              DataCell(Text(hrText)),
                              DataCell(Text(bpText)),
                              DataCell(Text(noteText)),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
