import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/category.dart';
import 'package:health_app/category_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Thêm bài tập mới (bắt buộc upload ảnh), hoặc sửa bài tập khi truyền [activity] (chỉ admin).
class ActivityTypeAddPage extends StatefulWidget {
  final String _title;
  final ActivityType? activity;
  const ActivityTypeAddPage({super.key, required this._title, this.activity});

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
  String? _newPickedPath;
  String? _error;

  @override
  void initState() {
    super.initState();
    ActivityType? a = widget.activity;
    if (a != null) {
      _nameController.text = a.name;
      _caloController.text = Helper.number(a.caloPerMinute);
      _descriptionController.text = a.description;
      _equipmentController.text = a.equipment ?? '';
      _benefitController.text = a.benefit ?? '';
      _noteController.text = a.note ?? '';
      _categoryId = a.categoryId;
      _intensity = a.intensity;
    }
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
  void dispose() {
    _nameController.dispose();
    _caloController.dispose();
    _descriptionController.dispose();
    _equipmentController.dispose();
    _benefitController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Đường dẫn ảnh đang hiển thị xem trước (ưu tiên ảnh vừa chọn mới, nếu không thì dùng ảnh cũ)
  String? get _previewImagePath {
    if (_newPickedPath != null && File(_newPickedPath!).existsSync()) {
      return _newPickedPath;
    }
    if (widget.activity?.hasValidImage == true) {
      return widget.activity!.image;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final previewPath = _previewImagePath;
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Khung chọn / xem trước hình ảnh bài tập
              Center(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: previewPath != null
                          ? Image.file(
                              File(previewPath),
                              width: 180,
                              height: 140,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 180,
                              height: 140,
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image, size: 42),
                                  SizedBox(height: 4),
                                  Text('Chưa chọn ảnh'),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _onChooseImage,
                      icon: const Icon(Icons.photo_camera),
                      label: Text(
                        previewPath != null
                            ? 'Đổi hình ảnh'
                            : 'Chọn hình ảnh *',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên bài tập'),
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
                decoration: const InputDecoration(
                  labelText: 'Calo tiêu hao mỗi phút',
                ),
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              TextFormField(
                controller: _equipmentController,
                decoration: const InputDecoration(
                  labelText: 'Dụng cụ (có thể bỏ trống)',
                ),
              ),
              TextFormField(
                controller: _benefitController,
                decoration: const InputDecoration(
                  labelText: 'Lợi ích (có thể bỏ trống)',
                ),
              ),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Lưu ý (có thể bỏ trống)',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _onCancel,
                    label: const Text('Hủy'),
                    icon: const Icon(Icons.cancel),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _onSave,
                    label: const Text('Lưu'),
                    icon: const Icon(Icons.save),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onChooseImage() async {
    ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện ảnh'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh mới'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final XFile? picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _newPickedPath = picked.path;
      _error = null;
    });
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

    // Khi thêm mới, bắt buộc phải upload hình ảnh
    if (widget.activity == null && _newPickedPath == null) {
      _setError('Vui lòng upload hình ảnh cho bài tập');
      return;
    }
    if (name.isEmpty || description.isEmpty) {
      _setError('Vui lòng nhập tên và mô tả');
      return;
    }
    if (_categoryId == null) {
      _setError('Hãy chọn nhóm bài tập');
      return;
    }
    if (calo == null || calo <= 0 || calo > 50) {
      _setError('Calo mỗi phút phải là số lớn hơn 0 và không quá 50');
      return;
    }

    String? finalImagePath = widget.activity?.image;
    File? newlySavedFile;

    // Nếu người dùng vừa chọn/upload ảnh mới thì copy vào thư mục của ứng dụng
    if (_newPickedPath != null) {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String ext = p.extension(_newPickedPath!).isEmpty
          ? '.jpg'
          : p.extension(_newPickedPath!);
      final String fileName =
          'activity_${DateTime.now().millisecondsSinceEpoch}$ext';
      newlySavedFile = await File(_newPickedPath!)
          .copy(p.join(appDir.path, fileName));
      finalImagePath = newlySavedFile.path;
    }

    ActivityType obj = ActivityType(
      id: widget.activity?.id,
      categoryId: _categoryId!,
      name: name,
      caloPerMinute: calo,
      intensity: _intensity,
      description: description,
      image: finalImagePath,
      equipment: _optional(_equipmentController),
      benefit: _optional(_benefitController),
      note: _optional(_noteController),
    );

    int ret = 0;
    try {
      if (widget.activity == null) {
        ret = await ActivityTypeRepository.add(obj);
      } else {
        ret = await ActivityTypeRepository.update(obj);
      }
    } catch (ex) {
      debugPrint(ex.toString());
    }

    if (ret > 0) {
      // Nếu đang sửa và có upload ảnh mới -> xóa file ảnh cũ khỏi máy
      if (widget.activity != null &&
          newlySavedFile != null &&
          widget.activity!.image != null &&
          widget.activity!.image!.isNotEmpty) {
        try {
          await File(widget.activity!.image!).delete();
        } catch (_) {}
      }
      if (!mounted) return;
      showMessage(
        context,
        widget.activity == null ? 'Đã thêm bài tập' : 'Đã cập nhật bài tập',
      );
      Navigator.pop(context, true);
    } else {
      if (newlySavedFile != null) {
        try {
          await newlySavedFile.delete();
        } catch (_) {}
      }
      if (!mounted) return;
      _setError('Lưu thất bại (tên bài tập có thể đã tồn tại)');
    }
  }
}
