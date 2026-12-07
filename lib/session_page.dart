import 'package:flutter/material.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';
import 'package:health_app/status.dart';
import 'package:health_app/status_repository.dart';
import 'package:health_app/workout_session.dart';
import 'package:health_app/workout_session_repository.dart';

class SessionPage extends StatefulWidget {
  final String _title;
  const SessionPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  String? _profileName;
  List<Status> _statuses = [];
  List<WorkoutSession> _items = [];
  int? _statusId;
  String? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? id = await SessionHelper.profileId;
    String? name = await SessionHelper.profileName;
    var statuses = await StatusRepository.getStatuses();
    var data = await WorkoutSessionRepository.getByProfile(
      id!,
      statusId: _statusId,
    );
    if (!mounted) return;
    setState(() {
      _profileName = name;
      _statuses = statuses;
      _items = data;
    });
  }

  List<WorkoutSession> get _filteredItems {
    if (_selectedDate == null) return _items;
    return _items.where((s) => s.date == _selectedDate).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _profileName == null
              ? widget._title
              : '${widget._title} ($_profileName)',
        ),
        actions: [
          IconButton(
            tooltip: 'Lọc theo ngày',
            onPressed: _onPickDate,
            icon: const Icon(Icons.calendar_today),
          ),
          if (_selectedDate != null)
            IconButton(
              tooltip: 'Bỏ lọc ngày',
              onPressed: () => setState(() => _selectedDate = null),
              icon: const Icon(Icons.clear),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildFilter(),
          if (_selectedDate != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Row(
                children: [
                  Text(
                    'Đang lọc ngày: ${Helper.displayDate(_selectedDate!)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          Expanded(
            child: visibleItems.isEmpty
                ? const Center(child: Text('Không có buổi tập phù hợp'))
                : ListView.builder(
                    itemCount: visibleItems.length,
                    itemBuilder: (context, index) =>
                        _buildItem(visibleItems[index]),
                  ),
          ),
        ],
      ),
    );
  }

  void _onPickDate() async {
    DateTime now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate != null
          ? (DateTime.tryParse(_selectedDate!) ?? now)
          : now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      String iso =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() => _selectedDate = iso);
    }
  }

  Widget _buildFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Tất cả'),
              selected: _statusId == null,
              onSelected: (_) => _onFilter(null),
            ),
          ),
          ..._statuses.map((status) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(status.name),
                selected: _statusId == status.id,
                onSelected: (_) => _onFilter(status.id),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildItem(WorkoutSession item) {
    bool pending = item.statusId == 1;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: () => _onDetails(item.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${Helper.displayDate(item.date)} • ${item.time}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (item.isOverdue)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Text(
                        'Quá hạn',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Chip(
                    label: Text(item.statusName ?? ''),
                    backgroundColor: Helper.statusColor(item.statusId)
                        .withValues(alpha: 0.2),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              Text(
                '${item.totalMinutes} phút • ${item.totalCalories.toStringAsFixed(0)} calo',
              ),
              if (item.note != null) Text('Ghi chú: ${item.note}'),
              if (pending)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _onComplete(item),
                        label: const Text('Hoàn thành'),
                        icon: const Icon(Icons.check),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _onChangeStatus(item, 3, 'Đã bỏ qua'),
                        label: const Text('Bỏ qua'),
                        icon: const Icon(Icons.skip_next),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _onFilter(int? statusId) {
    setState(() {
      _statusId = statusId;
    });
    _loadData();
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/session_details', arguments: id);
    _loadData();
  }

  void _onComplete(WorkoutSession item) {
    if (item.date.compareTo(Helper.today()) > 0) {
      showMessage(context, 'Chưa đến ngày tập, chưa thể hoàn thành');
      return;
    }
    _onChangeStatus(item, 2, 'Đã hoàn thành buổi tập');
  }

  void _onChangeStatus(
    WorkoutSession item,
    int statusId,
    String message,
  ) async {
    int ret = await WorkoutSessionRepository.updateStatus(item.id!, statusId);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, message);
      _loadData();
    } else {
      showMessage(context, 'Cập nhật thất bại');
    }
  }
}
