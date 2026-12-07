import 'package:flutter/material.dart';
import 'package:health_app/category.dart';
import 'package:health_app/category_add_page.dart';
import 'package:health_app/category_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Quản lý danh mục bài tập (chỉ admin): xem, thêm, sửa, xóa.
class CategoryPage extends StatefulWidget {
  final String _title;
  const CategoryPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  List<Category> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await CategoryRepository.getCategories();
    if (!mounted) return;
    setState(() {
      _items = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: () => _openForm(null),
              label: const Text('Thêm danh mục'),
              icon: const Icon(Icons.add),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                Category item = _items[index];
                return Card(
                  child: ListTile(
                    leading: Icon(Helper.categoryIcon(item.id!)),
                    title: Text(item.name),
                    trailing: Row(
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // category = null là thêm mới, có giá trị là sửa danh mục đó
  void _openForm(Category? category) async {
    var result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryAddPage(
          title: category == null ? 'Thêm danh mục' : 'Sửa danh mục',
          category: category,
        ),
      ),
    );
    if (result == true) {
      _loadItems();
    }
  }

  void _onDelete(Category item) async {
    // Danh mục đang có bài tập thì không cho xóa
    int count = await CategoryRepository.countActivityTypes(item.id!);
    if (!mounted) return;
    if (count > 0) {
      showMessage(
        context,
        'Không thể xóa: danh mục "${item.name}" đang có $count bài tập',
      );
      return;
    }
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa danh mục ${item.name}?'),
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
    int ret = await CategoryRepository.delete(item.id!);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa');
      _loadItems();
    } else {
      showMessage(context, 'Xóa thất bại');
    }
  }
}
