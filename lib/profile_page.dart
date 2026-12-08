import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:health_app/health_profile.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/session_helper.dart';

class ProfilePage extends StatefulWidget {
  final String _title;
  const ProfilePage({super.key, required this._title});
  @override
  State<StatefulWidget> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Member? _member;
  HealthProfile? _profile;

  void _loadMember() async {
    if (!await SessionHelper.requireLogin(context)) return;
    String? memberId = await SessionHelper.memberId;
    String? profileId = await SessionHelper.profileId;
    Member? obj = await MemberRepository.getMemberById(memberId!);
    if (!mounted) return;
    if (obj == null) {
      await SessionHelper.delete();
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }
    HealthProfile? profile = profileId != null
        ? await HealthProfileRepository.getHealthProfile(profileId)
        : await HealthProfileRepository.getFirstByMember(memberId);
    if (!mounted) return;
    setState(() {
      _member = obj;
      _profile = profile;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadMember();
  }

  bool get _hasValidAvatar {
    final path = _member?.avatar;
    return path != null && path.isNotEmpty && File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    String birthYearText = 'Chưa cập nhật';
    if (_profile != null) {
      int age = DateTime.now().year - _profile!.birthYear;
      birthYearText = '${_profile!.birthYear} ($age tuổi)';
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: _member == null
          ? const Center(child: Text('Đang tải...'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _hasValidAvatar ? _onViewAvatar : null,
                          child: CircleAvatar(
                            radius: 54,
                            backgroundImage: _hasValidAvatar
                                ? FileImage(File(_member!.avatar!))
                                : null,
                            child: _hasValidAvatar
                                ? null
                                : const Icon(Icons.person, size: 54),
                          ),
                        ),
                        if (_hasValidAvatar)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Bấm vào ảnh để xem phóng to',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _onChooseImageSource,
                              icon: const Icon(Icons.photo_camera),
                              label: Text(
                                _hasValidAvatar ? 'Đổi ảnh' : 'Tải ảnh lên',
                              ),
                            ),
                            if (_hasValidAvatar)
                              OutlinedButton.icon(
                                onPressed: _onDeleteAvatar,
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                label: const Text(
                                  'Xóa ảnh',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 32),
                  Table(
                    columnWidths: const {0: FixedColumnWidth(95)},
                    children: [
                      _row('Email', _member!.email),
                      _row('Họ', _member!.surname),
                      _row('Tên', _member!.givenName),
                      _row('Năm sinh', birthYearText),
                      _row('Vai trò', _member!.roleName ?? ''),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _onEditInfo,
                        label: const Text('Chỉnh sửa thông tin'),
                        icon: const Icon(Icons.edit),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onChangePassword,
                        label: const Text('Đổi mật khẩu'),
                        icon: const Icon(Icons.lock_reset),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  TableRow _row(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Padding(padding: const EdgeInsets.all(6), child: Text(value)),
      ],
    );
  }

  void _onEditInfo() async {
    if (_member == null || _profile == null) return;
    final surnameController = TextEditingController(text: _member!.surname);
    final givenNameController = TextEditingController(text: _member!.givenName);
    final birthYearController = TextEditingController(
      text: '${_profile!.birthYear}',
    );
    String? error;
    int currentYear = DateTime.now().year;

    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Chỉnh sửa thông tin'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: surnameController,
                      decoration: const InputDecoration(labelText: 'Họ'),
                    ),
                    TextField(
                      controller: givenNameController,
                      decoration: const InputDecoration(labelText: 'Tên'),
                    ),
                    TextField(
                      controller: birthYearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Năm sinh'),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    String surname = surnameController.text.trim();
                    String givenName = givenNameController.text.trim();
                    int? birthYear = int.tryParse(
                      birthYearController.text.trim(),
                    );
                    String? msg;
                    if (surname.isEmpty || givenName.isEmpty) {
                      msg = 'Vui lòng nhập đầy đủ họ và tên';
                    } else if (birthYear == null ||
                        birthYear < 1900 ||
                        birthYear > currentYear) {
                      msg = 'Năm sinh phải từ 1900 đến $currentYear';
                    }
                    if (msg != null) {
                      setLocal(() {
                        error = msg;
                      });
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    if (ok != true || _member == null || _profile == null) return;
    String surname = surnameController.text.trim();
    String givenName = givenNameController.text.trim();
    int birthYear = int.parse(birthYearController.text.trim());

    int ret = await MemberRepository.updateAccountInfo(
      memberId: _member!.id,
      profileId: _profile!.id,
      surname: surname,
      givenName: givenName,
      birthYear: birthYear,
    );

    if (ret > 0) {
      HealthProfile? updatedProfile =
          await HealthProfileRepository.getHealthProfile(_profile!.id);
      if (updatedProfile != null) {
        await SessionHelper.saveProfile(updatedProfile);
      }
      if (!mounted) return;
      showMessage(context, 'Đã cập nhật thông tin tài khoản');
      _loadMember();
    } else {
      if (!mounted) return;
      showMessage(context, 'Cập nhật thông tin thất bại');
    }
  }

  void _onViewAvatar() {
    if (!_hasValidAvatar) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: Image.file(File(_member!.avatar!), fit: BoxFit.contain),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
    );
  }

  void _onChooseImageSource() async {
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
    if (source == null || _member == null) return;

    final XFile? picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    // Lưu bản sao vào thư mục riêng của ứng dụng để giữ ảnh lâu dài
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String ext = p.extension(picked.path).isEmpty
        ? '.jpg'
        : p.extension(picked.path);
    final String fileName =
        'avatar_${_member!.id}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final File savedFile = await File(picked.path)
        .copy(p.join(appDir.path, fileName));

    // Xóa file ảnh cũ nếu có
    if (_hasValidAvatar) {
      try {
        await File(_member!.avatar!).delete();
      } catch (_) {}
    }

    int ret = await MemberRepository.updateAvatar(_member!.id, savedFile.path);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã cập nhật ảnh đại diện');
      _loadMember();
    } else {
      showMessage(context, 'Cập nhật ảnh thất bại');
    }
  }

  // Xóa ảnh đại diện
  void _onDeleteAvatar() async {
    if (!_hasValidAvatar || _member == null) return;
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa ảnh đại diện?'),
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

    try {
      await File(_member!.avatar!).delete();
    } catch (_) {}

    int ret = await MemberRepository.updateAvatar(_member!.id, null);
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã xóa ảnh đại diện');
      _loadMember();
    }
  }

  // Hộp thoại đổi mật khẩu
  void _onChangePassword() async {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    String? error;
    bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Đổi mật khẩu'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: oldController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu cũ',
                      ),
                    ),
                    TextField(
                      controller: newController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu mới (ít nhất 6 ký tự)',
                      ),
                    ),
                    TextField(
                      controller: confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Xác nhận mật khẩu mới',
                      ),
                    ),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    String oldPass = oldController.text.trim();
                    String newPass = newController.text.trim();
                    String confirm = confirmController.text.trim();
                    String? msg;
                    if (oldPass.isEmpty || newPass.isEmpty || confirm.isEmpty) {
                      msg = 'Vui lòng nhập đủ các ô';
                    } else if (!BCrypt.checkpw(oldPass, _member!.password)) {
                      msg = 'Mật khẩu cũ không đúng';
                    } else if (newPass.length < 6) {
                      msg = 'Mật khẩu mới phải từ 6 ký tự';
                    } else if (newPass != confirm) {
                      msg = 'Xác nhận mật khẩu mới không khớp';
                    } else if (newPass == oldPass) {
                      msg = 'Mật khẩu mới phải khác mật khẩu cũ';
                    }
                    if (msg != null) {
                      setLocal(() {
                        error = msg;
                      });
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Đổi mật khẩu'),
                ),
              ],
            );
          },
        );
      },
    );
    String newPassword = newController.text.trim();
    if (ok != true || _member == null) return;
    int ret = await MemberRepository.updatePassword(
      _member!.id,
      BCrypt.hashpw(newPassword, BCrypt.gensalt()),
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã đổi mật khẩu');
      _loadMember();
    } else {
      showMessage(context, 'Đổi mật khẩu thất bại');
    }
  }
}
