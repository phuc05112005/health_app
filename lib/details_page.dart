import 'dart:io';

import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/plan.dart';
import 'package:health_app/plan_repository.dart';
import 'package:health_app/session_helper.dart';

class DetailsPage extends StatefulWidget {
  final String _title;
  const DetailsPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  ActivityType? _item;
  List<ActivityType> _relation = [];
  String? _profileId;
  bool _loaded = false;

  void _loadItem(int id) async {
    String? pid = await SessionHelper.profileId;
    ActivityType? item = await ActivityTypeRepository.getActivityType(id);
    List<ActivityType> relation = [];
    if (item != null) {
      relation = await ActivityTypeRepository.getRelation(id, item.categoryId);
    }
    if (!mounted) return;
    setState(() {
      _profileId = pid;
      _item = item;
      _relation = relation;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    int id = ModalRoute.of(context)!.settings.arguments as int;
    _loadItem(id);
  }

  TableRow _row(String label, String value) {
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.all(6), child: Text(label)),
        Padding(padding: const EdgeInsets.all(6), child: Text(value)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_item == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget._title)),
        body: const Center(child: Text('Đang tải...')),
      );
    }
    ActivityType item = _item!;
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item.hasValidImage
                  ? Image.file(
                      File(item.image!),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: double.infinity,
                      height: 140,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      child: Icon(
                        Helper.categoryIcon(item.categoryId),
                        size: 64,
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(item.description),
            const SizedBox(height: 8),
            Table(
              columnWidths: const {0: FixedColumnWidth(100)},
              children: [
                _row('Nhóm', item.categoryName ?? ''),
                _row('Mức độ', item.intensity),
                _row('Calo/phút', Helper.number(item.caloPerMinute)),
                if (item.equipment != null) _row('Dụng cụ', item.equipment!),
                if (item.benefit != null) _row('Lợi ích', item.benefit!),
                if (item.note != null) _row('Lưu ý', item.note!),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _onAddPlan,
              label: const Text('Thêm vào kế hoạch'),
              icon: const Icon(Icons.add_task),
            ),
            if (_relation.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Bài tập cùng nhóm',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ..._relation.map((r) {
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: r.hasValidImage
                        ? Image.file(
                            File(r.image!),
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 44,
                            height: 44,
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            child: Icon(Helper.categoryIcon(r.categoryId)),
                          ),
                  ),
                  title: Text(r.name),
                  subtitle: Text('${Helper.number(r.caloPerMinute)} calo/phút'),
                  onTap: () => Navigator.popAndPushNamed(
                    context,
                    '/details',
                    arguments: r.id,
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Future<int?> _askMinutes() {
    final controller = TextEditingController(text: '30');
    String? error;
    return showDialog<int>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: Text('Thêm ${_item!.name} vào kế hoạch'),
              content: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Số phút (5 -> 600)',
                  errorText: error,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    int? minutes = Helper.parseInt(controller.text);
                    if (minutes == null || minutes < 5 || minutes > 600) {
                      setLocal(() {
                        error = 'Số phút phải từ 5 đến 600';
                      });
                      return;
                    }
                    Navigator.pop(ctx, minutes);
                  },
                  child: const Text('Thêm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _onAddPlan() async {
    if (_profileId == null) {
      showMessage(context, 'Vui lòng đăng nhập để thêm vào kế hoạch');
      return;
    }
    int? minutes = await _askMinutes();
    if (minutes == null) return;
    int ret = await PlanRepository.add(
      Plan(
        profileId: _profileId!,
        activityTypeId: _item!.id!,
        minutes: minutes,
      ),
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã thêm $minutes phút ${_item!.name} vào kế hoạch');
    } else {
      showMessage(context, 'Thêm vào kế hoạch thất bại');
    }
  }
}
