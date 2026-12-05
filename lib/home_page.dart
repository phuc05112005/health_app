import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/category.dart';
import 'package:health_app/category_repository.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/reminder_helper.dart';
import 'package:health_app/session_helper.dart';

class HomePage extends StatefulWidget {
  final String _title;
  const HomePage({super.key, required this._title});

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _memberId;
  String? _role;
  String? _email;
  String? _profileName;
  List<String> _reminders = [];
  List<Category> _categories = [];
  List<ActivityType> _activityTypes = [];
  int? _categoryId;

  Future<void> _loadData() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    String? eml = await SessionHelper.email;
    String? pid = await SessionHelper.profileId;
    // Hồ sơ không còn trong database (ví dụ vừa xóa DB để demo lại) thì đăng xuất
    if (pid != null &&
        await HealthProfileRepository.getHealthProfile(pid) == null) {
      await SessionHelper.delete();
      mid = null;
      role = null;
      eml = null;
      pid = null;
    }
    String? pname = await SessionHelper.profileName;
    // Phải có cả tài khoản lẫn hồ sơ đang xem mới tính là đã đăng nhập
    bool loggedIn = mid != null && role != null && pid != null;
    List<String> reminders = [];
    if (pid != null && loggedIn) {
      reminders = await ReminderHelper.getReminders(pid);
    }
    if (!mounted) return;
    setState(() {
      _memberId = loggedIn ? mid : null;
      _role = loggedIn ? role : null;
      _email = loggedIn ? eml : null;
      _profileName = loggedIn ? pname : null;
      _reminders = reminders;
    });
  }

  void _loadCategories() async {
    var data = await CategoryRepository.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = data;
    });
  }

  void _loadActivityTypes() async {
    List<ActivityType> data;
    if (_categoryId != null) {
      data = await ActivityTypeRepository.getActivityTypesByCategory(
        _categoryId!,
      );
    } else {
      data = await ActivityTypeRepository.getActivityTypes();
    }
    if (!mounted) return;
    setState(() {
      _activityTypes = data;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadCategories();
    _loadActivityTypes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._title)),
      body: Column(
        children: [
          if (_memberId != null) _buildCurrentProfile(),
          if (_reminders.isNotEmpty) _buildReminders(),
          _buildCategories(),
          Expanded(child: _buildGrid()),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: const EdgeInsets.all(8),
          children: [
            if (_memberId == null) ...[
              ElevatedButton.icon(
                onPressed: _onLogin,
                label: Text('Đăng nhập'),
                icon: Icon(Icons.login),
              ),
              ElevatedButton.icon(
                onPressed: _onRegister,
                label: Text('Đăng ký'),
                icon: Icon(Icons.person),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: () => _go('/profile'),
                label: Text(_email != null ? _email! : 'Hồ sơ'),
                icon: Icon(Icons.details),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/health_profile'),
                label: Text('Hồ sơ người thân'),
                icon: Icon(Icons.family_restroom),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/plan'),
                label: Text('Kế hoạch hôm nay'),
                icon: Icon(Icons.checklist),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/schedule'),
                label: Text('Lịch tập'),
                icon: Icon(Icons.event),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/activities'),
                label: Text('Nhật ký tập luyện'),
                icon: Icon(Icons.directions_run),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/metrics'),
                label: Text('Chỉ số cơ thể'),
                icon: Icon(Icons.monitor_weight),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/goal'),
                label: Text('Mục tiêu'),
                icon: Icon(Icons.flag),
              ),
              ElevatedButton.icon(
                onPressed: () => _go('/stats'),
                label: Text('Thống kê'),
                icon: Icon(Icons.bar_chart),
              ),
              // Chỉ admin thấy Thành viên, Vai trò, Quản lý bài tập
              if (_role == 'admin') ...[
                ElevatedButton.icon(
                  onPressed: () => _go('/member'),
                  label: Text('Thành viên'),
                  icon: Icon(Icons.people),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/role'),
                  label: Text('Vai trò'),
                  icon: Icon(Icons.security),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/health_overview'),
                  label: Text('Sức khỏe thành viên'),
                  icon: Icon(Icons.monitor_heart),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/activity_type'),
                  label: Text('Quản lý bài tập'),
                  icon: Icon(Icons.fitness_center),
                ),
              ],
              ElevatedButton.icon(
                onPressed: _onLogout,
                label: Text('Đăng xuất'),
                icon: Icon(Icons.logout),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Cho biết đang xem hồ sơ của ai, bấm "Đổi" để chọn người khác
  Widget _buildCurrentProfile() {
    return Card(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            const Icon(Icons.person),
            const SizedBox(width: 8),
            Expanded(child: Text('Đang xem hồ sơ: ${_profileName ?? ''}')),
            ElevatedButton.icon(
              onPressed: () => _open('/health_profile'),
              label: const Text('Đổi'),
              icon: const Icon(Icons.swap_horiz),
            ),
          ],
        ),
      ),
    );
  }

  // Khung nhắc nhở (chỉ hiện khi đã đăng nhập và có nhắc nhở)
  Widget _buildReminders() {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications_active),
                const SizedBox(width: 8),
                Text('Nhắc nhở', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            ..._reminders.map((text) => Text('• $text')),
          ],
        ),
      ),
    );
  }

  // Các chip lọc theo nhóm bài tập
  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: _categories.map((item) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(item.name),
              selected: _categoryId == item.id,
              onSelected: (bool selected) {
                setState(() {
                  _categoryId = selected ? item.id : null;
                });
                _loadActivityTypes();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // Lưới bài tập
  Widget _buildGrid() {
    if (_activityTypes.isEmpty) {
      return const Center(child: Text('Không có bài tập'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: _activityTypes.length,
      itemBuilder: (context, index) {
        ActivityType item = _activityTypes[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Icon(Helper.categoryIcon(item.categoryId), size: 40),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${Helper.number(item.caloPerMinute)} calo/phút • ${item.intensity}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                ElevatedButton.icon(
                  onPressed: () => _onDetails(item.id!),
                  label: Text('Chi tiết'),
                  icon: Icon(Icons.info),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/details', arguments: id);
    await _loadData();
  }

  // Mở trang chức năng, quay về thì tải lại nhắc nhở và hồ sơ đang xem
  void _open(String route) async {
    await Navigator.pushNamed(context, route);
    await _loadData();
  }

  // Giống _open nhưng đóng menu bên phải trước
  void _go(String route) {
    Navigator.pop(context);
    _open(route);
  }

  void _onLogin() async {
    Navigator.pop(context); // đóng menu
    var result = await Navigator.pushNamed(context, '/login');
    if (result == true) {
      await _loadData();
    }
  }

  void _onRegister() async {
    Navigator.pop(context); // đóng menu
    await Navigator.pushNamed(context, "/register");
  }

  void _onLogout() async {
    Navigator.pop(context); // đóng menu
    await SessionHelper.delete();
    await _loadData();
  }
}
