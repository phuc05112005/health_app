import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/category.dart';
import 'package:health_app/category_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Trang thêm bài tập mới vào thư viện (chỉ admin).
class ActivityTypeAddPage extends StatefulWidget {
  final String _title;
  const ActivityTypeAddPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _ActivityTypeAddPageState();
}

class _ActivityTypeAddPageState extends State<ActivityTypeAddPage> {
  final _nameController = TextEditingController();
  final _caloController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _equipmentController = TextEditingController();
  final _benefitController = TextEditingController();
  final _noteController = TextEditingController();
  final List<String> _intensities = ['Nhẹ', 'Vừa', 'Cao'];
  List<Category> _categories = [];
  int? _categoryId;
  String _intensity = 'Vừa';
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    if (!await SessionHelper.requireAdmin(context)) return;
    var data = await CategoryRepository.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = data;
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
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Tên bài tập'),
              ),
              const SizedBox(height: 8),
              Text('Nhóm', style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: _categories.map((item) {
                  return FilterChip(
                    label: Text(item.name),
                    selected: _categoryId == item.id,
                    onSelected: (bool selected) {
                      setState(() {
                        _categoryId = item.id;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text('Mức độ', style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: _intensities.map((text) {
                  return FilterChip(
                    label: Text(text),
                    selected: _intensity == text,
                    onSelected: (bool selected) {
                      setState(() {
                        _intensity = text;
                      });
                    },
                  );
                }).toList(),
              ),
              TextFormField(
                controller: _caloController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Calo tiêu hao mỗi phút'),
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: 'Mô tả'),
              ),
              TextFormField(
                controller: _equipmentController,
                decoration: InputDecoration(labelText: 'Dụng cụ (có thể bỏ trống)'),
              ),
              TextFormField(
                controller: _benefitController,
                decoration: InputDecoration(labelText: 'Lợi ích (có thể bỏ trống)'),
              ),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(labelText: 'Lưu ý (có thể bỏ trống)'),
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

  // Ô bỏ trống thì lưu NULL
  String? _optional(TextEditingController controller) {
    String text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  void _onSave() async {
    String name = _nameController.text.trim();
    String description = _descriptionController.text.trim();
    double? calo = Helper.parseDouble(_caloController.text);
    if (name.isEmpty || description.isEmpty) {
      _setError('Vui lòng nhập tên và mô tả');
      return;
    }
    if (_categoryId == null) {
      _setError('Hãy chọn nhóm bài tập');
      return;
    }
    if (calo == null || calo <= 0 || calo > 50) {
      _setError('Calo mỗi phút phải là số từ 0 đến 50');
      return;
    }
    int ret = 0;
    try {
      ret = await ActivityTypeRepository.add(
        ActivityType(
          categoryId: _categoryId!,
          name: name,
          caloPerMinute: calo,
          intensity: _intensity,
          description: description,
          equipment: _optional(_equipmentController),
          benefit: _optional(_benefitController),
          note: _optional(_noteController),
        ),
      );
    } catch (ex) {
      debugPrint(ex.toString()); // thường do trùng tên bài tập
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã thêm bài tập');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu thất bại (tên bài tập có thể đã tồn tại)');
    }
  }
}
