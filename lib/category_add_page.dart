import 'package:flutter/material.dart';
import 'package:health_app/category.dart';
import 'package:health_app/category_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Thêm danh mục mới, hoặc sửa tên khi truyền [category] (chỉ admin).
class CategoryAddPage extends StatefulWidget {
  final String _title;
  final Category? category;
  const CategoryAddPage({super.key, required this._title, this.category});

  @override
  State<StatefulWidget> createState() => _CategoryAddPageState();
}

class _CategoryAddPageState extends State<CategoryAddPage> {
  final _nameController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.category?.name ?? '';
    _checkAdmin();
  }

  void _checkAdmin() async {
    await SessionHelper.requireAdmin(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Tên danh mục'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Biểu tượng: '),
                  Icon(Helper.categoryIcon(widget.category?.id ?? 0)),
                  const Text(' (mặc định theo danh mục)'),
                ],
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
    String name = _nameController.text.trim();
    if (name.isEmpty) {
      _setError('Vui lòng nhập tên danh mục');
      return;
    }
    int ret = 0;
    try {
      if (widget.category == null) {
        ret = await CategoryRepository.add(Category(name: name));
      } else {
        ret = await CategoryRepository.update(
          Category(id: widget.category!.id, name: name),
        );
      }
    } catch (ex) {
      debugPrint(ex.toString()); // thường do trùng tên danh mục
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã lưu danh mục');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu thất bại (tên danh mục có thể đã tồn tại)');
    }
  }
}
