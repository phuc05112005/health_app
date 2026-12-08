import 'dart:io';

import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_add_page.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Quản lý thư viện bài tập (chỉ admin): xem có phân trang, thêm, sửa, xóa.
class ActivityTypePage extends StatefulWidget {
  final String _title;
  const ActivityTypePage({super.key, required String title}) : _title = title;

  @override
  State<StatefulWidget> createState() => _ActivityTypePageState();
}

class _ActivityTypePageState extends State<ActivityTypePage> {
  static const int _pageSize = 6;
  final ScrollController _scrollController = ScrollController();
  List<ActivityType> _items = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadItems() async {
    if (!await SessionHelper.requireAdmin(context)) return;

    int total = await ActivityTypeRepository.countFiltered();
    int totalPages = total == 0 ? 1 : (total / _pageSize).ceil();
    int targetPage = _currentPage > totalPages ? totalPages : _currentPage;
    if (targetPage < 1) targetPage = 1;

    var data = await ActivityTypeRepository.getPaged(
      page: targetPage,
      pageSize: _pageSize,
    );
    if (!mounted) return;
    setState(() {
      _totalItems = total;
      _totalPages = totalPages;
      _currentPage = targetPage;
      _items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: ElevatedButton.icon(
                onPressed: () => _openForm(null),
                label: const Text('Thêm bài tập'),
                icon: const Icon(Icons.add),
              ),
            ),
            if (_items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Chưa có bài tập nào')),
              )
            else ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  dataRowMinHeight: 56,
                  dataRowMaxHeight: 64,
                  columns: const [
                    DataColumn(label: Text('Ảnh')),
                    DataColumn(label: Text('Tên')),
                    DataColumn(label: Text('Nhóm')),
                    DataColumn(label: Text('Calo/phút')),
                    DataColumn(label: Text('Mức độ')),
                    DataColumn(label: Text('Lệnh')),
                  ],
                  rows: _items.map((item) {
                    return DataRow(
                      cells: [
                        DataCell(
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: item.hasValidImage
                                ? Image.file(
                                    File(item.image!),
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
                                    child: Icon(
                                      Helper.categoryIcon(item.categoryId),
                                      size: 24,
                                    ),
                                  ),
                          ),
                        ),
                        DataCell(Text(item.name)),
                        DataCell(Text(item.categoryName ?? '')),
                        DataCell(Text(Helper.number(item.caloPerMinute))),
                        DataCell(Text(item.intensity)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Sửa',
                                onPressed: () => _openForm(item),
                                icon: const Icon(Icons.edit),
                              ),
                              IconButton(
                                tooltip: 'Xóa',
                                onPressed: () => _onDelete(item),
                                icon: const Icon(Icons.delete),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              _buildPagination(),
            ],
          ],
        ),
      ),
    );
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _loadItems();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Trang trước',
                onPressed: _currentPage > 1
                    ? () => _goToPage(_currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              ...List.generate(_totalPages, (index) {
                int page = index + 1;
                bool isSelected = page == _currentPage;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: isSelected
                      ? ElevatedButton(onPressed: () {}, child: Text('$page'))
                      : OutlinedButton(
                          onPressed: () => _goToPage(page),
                          child: Text('$page'),
                        ),
                );
              }),
              IconButton(
                tooltip: 'Trang sau',
                onPressed: _currentPage < _totalPages
                    ? () => _goToPage(_currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Trang $_currentPage / $_totalPages',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _openForm(ActivityType? activity) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActivityTypeAddPage(
          title: activity == null ? 'Thêm bài tập' : 'Sửa bài tập',
          activity: activity,
        ),
      ),
    );
    if (result == true) {
      _loadItems();
    }
  }

  void _onDelete(ActivityType item) async {
    int usage = await ActivityTypeRepository.countUsage(item.id!);
    if (!mounted) return;
    if (usage > 0) {
      showMessage(
        context,
        'Không thể xóa: bài tập đang có trong kế hoạch hoặc buổi tập',
      );
      return;
    }
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa bài tập ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    int ret = await ActivityTypeRepository.delete(item.id!);
    if (ret > 0) {
      // Xóa luôn file hình ảnh đính kèm của bài tập trên máy
      if (item.hasValidImage) {
        try {
          await File(item.image!).delete();
        } catch (_) {}
      }
      if (!mounted) return;
      showMessage(context, 'Đã xóa');
      _loadItems();
    } else {
      if (!mounted) return;
      showMessage(context, 'Xóa thất bại');
    }
  }
}
