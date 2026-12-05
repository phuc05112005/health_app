import 'package:flutter/material.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/session_helper.dart';

/// Thêm người thân. Nếu nhận id hồ sơ qua arguments thì là sửa hồ sơ đó.
class HealthProfileAddPage extends StatefulWidget {
  final String _title;
  const HealthProfileAddPage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HealthProfileAddPageState();
}

class _HealthProfileAddPageState extends State<HealthProfileAddPage> {
  final _nameController = TextEditingController();
  final _birthYearController = TextEditingController();
  final List<String> _relationships = ['Vợ/Chồng', 'Con', 'Bố', 'Mẹ', 'Khác'];
  String _relationship = 'Con';
  String? _memberId;
  HealthProfile? _editing;
  bool _loaded = false;
  String? _error;

  void _loadData(String? id) async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? mid = await SessionHelper.memberId;
    HealthProfile? obj;
    if (id != null) {
      obj = await HealthProfileRepository.getHealthProfile(id);
      // Chỉ được sửa hồ sơ của chính tài khoản mình
      if (obj != null && obj.memberId != mid) obj = null;
    }
    if (!mounted) return;
    setState(() {
      _memberId = mid;
      _editing = obj;
      if (obj != null) {
        _nameController.text = obj.name;
        _birthYearController.text = '${obj.birthYear}';
        _relationship = obj.relationship;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    Object? args = ModalRoute.of(context)!.settings.arguments;
    _loadData(args is String ? args : null);
  }

  @override
  Widget build(BuildContext context) {
    bool isSelf = _editing != null && _editing!.relationship == 'Bản thân';
    return Scaffold(
      appBar: AppBar(title: Text(_editing == null ? widget._title : 'Sửa hồ sơ')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Họ và tên'),
              ),
              TextFormField(
                controller: _birthYearController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Năm sinh (ví dụ 1975)'),
              ),
              const SizedBox(height: 8),
              // Hồ sơ "Bản thân" thì không đổi quan hệ
              if (!isSelf) ...[
                Text('Quan hệ', style: Theme.of(context).textTheme.titleMedium),
                Wrap(
                  spacing: 8,
                  children: _relationships.map((text) {
                    return FilterChip(
                      label: Text(text),
                      selected: _relationship == text,
                      onSelected: (bool selected) {
                        setState(() {
                          _relationship = text;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],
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
    if (_memberId == null) return;
    String name = _nameController.text.trim();
    int? year = Helper.parseInt(_birthYearController.text);
    if (name.isEmpty) {
      _setError('Vui lòng nhập họ và tên');
      return;
    }
    if (year == null || year < 1900 || year > DateTime.now().year) {
      _setError('Năm sinh không hợp lệ');
      return;
    }
    int ret = 0;
    if (_editing == null) {
      ret = await HealthProfileRepository.add(
        HealthProfile(
          id: Helper.randomString(32),
          memberId: _memberId!,
          name: name,
          relationship: _relationship,
          birthYear: year,
        ),
      );
    } else {
      HealthProfile obj = HealthProfile(
        id: _editing!.id,
        memberId: _editing!.memberId,
        name: name,
        relationship: _editing!.relationship == 'Bản thân'
            ? 'Bản thân'
            : _relationship,
        birthYear: year,
      );
      ret = await HealthProfileRepository.update(obj);
      // Đang xem chính hồ sơ này thì cập nhật luôn tên hiển thị
      if (ret > 0 && await SessionHelper.profileId == obj.id) {
        await SessionHelper.saveProfile(obj);
      }
    }
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã lưu hồ sơ');
      Navigator.pop(context, true);
    } else {
      _setError('Lưu thất bại');
    }
  }
}
