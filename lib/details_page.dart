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
    String? mid = await SessionHelper.profileId;
    ActivityType? item = await ActivityTypeRepository.getActivityType(id);
    List<ActivityType> relation = [];
    if (item != null) {
      relation = await ActivityTypeRepository.getRelation(id, item.categoryId);
    }
    if (!mounted) return;
    setState(() {
      _profileId = mid;
      _item = item;
      _relation = relation;
    });
  }

  // Nhận id bài tập từ Navigator.pushNamed(arguments: id), chỉ tải một lần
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
            Center(child: Icon(Helper.categoryIcon(item.categoryId), size: 64)),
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
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _onAddPlan,
                  label: Text('Thêm vào kế hoạch'),
                  icon: Icon(Icons.add_task),
                ),
                ElevatedButton.icon(
                  onPressed: _onSchedule,
                  label: Text('Lên lịch tập'),
                  icon: Icon(Icons.event),
                ),
              ],
            ),
            if (_relation.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Bài tập cùng nhóm',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ..._relation.map((r) {
                return ListTile(
                  leading: Icon(Helper.categoryIcon(r.categoryId)),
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

  void _onAddPlan() async {
    if (_profileId == null) {
      showMessage(context, 'Vui lòng đăng nhập để thêm vào kế hoạch');
      return;
    }
    int ret = await PlanRepository.add(
      Plan(profileId: _profileId!, activityTypeId: _item!.id!, minutes: 30),
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã thêm 30 phút vào kế hoạch hôm nay');
    } else {
      showMessage(context, 'Thêm vào kế hoạch thất bại');
    }
  }

  void _onSchedule() async {
    if (_profileId == null) {
      showMessage(context, 'Vui lòng đăng nhập để lên lịch tập');
      return;
    }
    await Navigator.pushNamed(context, '/schedule_add', arguments: _item!.id);
  }
}
