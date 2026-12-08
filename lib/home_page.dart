import 'dart:io';

import 'package:flutter/material.dart';
import 'package:health_app/activity_type.dart';
import 'package:health_app/activity_type_repository.dart';
import 'package:health_app/category.dart';
import 'package:health_app/category_repository.dart';
import 'package:health_app/health_profile_repository.dart';
import 'package:health_app/helper.dart';
import 'package:health_app/member_repository.dart';
import 'package:health_app/plan_repository.dart';
import 'package:health_app/reminder_helper.dart';
import 'package:health_app/session_helper.dart';

class HomePage extends StatefulWidget {
  final String _title;
  const HomePage({super.key, required String title}) : _title = title;

  @override
  State<StatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const int _pageSize = 6;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalItems = 0;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _memberId;
  String? _role;
  String? _email;
  String? _avatarPath;
  String? _profileName;

  int _planCount = 0;
  List<String> _reminders = [];

  List<Category> _categories = [];
  List<ActivityType> _activityTypes = [];
  int? _categoryId;

  Future<void> _loadData() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    String? eml = await SessionHelper.email;
    String? pid = await SessionHelper.profileId;
    if (pid != null &&
        await HealthProfileRepository.getHealthProfile(pid) == null) {
      await SessionHelper.delete();
      mid = null;
      role = null;
      eml = null;
      pid = null;
    }
    String? pname = await SessionHelper.profileName;
    bool loggedIn = mid != null && role != null && pid != null;
    List<String> reminders = [];
    int planCount = 0;
    String? avatarPath;
    if (pid != null && loggedIn) {
      reminders = await ReminderHelper.getReminders(pid);
      planCount = await PlanRepository.countByProfile(pid);
      var member = await MemberRepository.getMemberById(mid);
      avatarPath = member?.avatar;
    }
    if (!mounted) return;
    setState(() {
      _memberId = loggedIn ? mid : null;
      _role = loggedIn ? role : null;
      _email = loggedIn ? eml : null;
      _avatarPath = loggedIn ? avatarPath : null;
      _profileName = loggedIn ? pname : null;
      _reminders = reminders;
      _planCount = planCount;
    });
  }

  void _loadCategories() async {
    var data = await CategoryRepository.getCategories();
    if (!mounted) return;
    bool needReload = false;
    setState(() {
      _categories = data;
      if (_categoryId != null && !data.any((c) => c.id == _categoryId)) {
        _categoryId = null;
        _currentPage = 1;
        needReload = true;
      }
    });
    if (needReload) {
      _loadActivityTypes();
    }
  }

  void _loadActivityTypes() async {
    String keyword = _searchController.text.trim();
    int total = await ActivityTypeRepository.countFiltered(
      categoryId: _categoryId,
      keyword: keyword,
    );
    int totalPages = total == 0 ? 1 : (total / _pageSize).ceil();

    int targetPage = _currentPage > totalPages ? totalPages : _currentPage;
    if (targetPage < 1) targetPage = 1;

    List<ActivityType> data = await ActivityTypeRepository.getPaged(
      page: targetPage,
      pageSize: _pageSize,
      categoryId: _categoryId,
      keyword: keyword,
    );
    if (!mounted) return;
    setState(() {
      _totalItems = total;
      _totalPages = totalPages;
      _currentPage = targetPage;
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
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool get _hasValidAvatar {
    return _avatarPath != null &&
        _avatarPath!.isNotEmpty &&
        File(_avatarPath!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    bool loggedIn = _memberId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          loggedIn ? (_profileName ?? widget._title) : widget._title,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Kế hoạch tập',
            onPressed: _onPlan,
            icon: Badge(
              isLabelVisible: _planCount > 0,
              label: Text('$_planCount'),
              child: const Icon(Icons.checklist),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_reminders.isNotEmpty) _buildReminders(),
          _buildSearch(),
          _buildCategories(),
          Expanded(
            child: _activityTypes.isEmpty
                ? const Center(child: Text('Không có bài tập'))
                : SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        _buildGrid(),
                        if (_totalItems > 0) _buildPagination(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: [
              if (!loggedIn) ...[
                ElevatedButton.icon(
                  onPressed: _onLogin,
                  label: const Text('Đăng nhập'),
                  icon: const Icon(Icons.login),
                ),
                ElevatedButton.icon(
                  onPressed: _onRegister,
                  label: const Text('Đăng ký'),
                  icon: const Icon(Icons.person),
                ),
              ] else ...[
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _go('/profile'),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: _hasValidAvatar
                                ? FileImage(File(_avatarPath!))
                                : null,
                            child: _hasValidAvatar
                                ? null
                                : const Icon(Icons.person, size: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _profileName ?? 'Tài khoản',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  _email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/profile'),
                  label: const Text('Tài khoản'),
                  icon: const Icon(Icons.account_circle),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/plan'),
                  label: const Text('Kế hoạch'),
                  icon: const Icon(Icons.checklist),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/sessions'),
                  label: const Text('Lịch tập'),
                  icon: const Icon(Icons.event_available),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/metrics'),
                  label: const Text('Chỉ số cơ thể'),
                  icon: const Icon(Icons.monitor_weight),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/goal'),
                  label: const Text('Mục tiêu'),
                  icon: const Icon(Icons.flag),
                ),
                ElevatedButton.icon(
                  onPressed: () => _go('/stats'),
                  label: const Text('Thống kê'),
                  icon: const Icon(Icons.bar_chart),
                ),
                if (_role == 'admin') ...[
                  const Divider(),
                  ElevatedButton.icon(
                    onPressed: () => _go('/member'),
                    label: const Text('Thành viên'),
                    icon: const Icon(Icons.people),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _go('/category'),
                    label: const Text('Quản lý danh mục'),
                    icon: const Icon(Icons.category),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _go('/activity_type'),
                    label: const Text('Quản lý bài tập'),
                    icon: const Icon(Icons.fitness_center),
                  ),
                  // ElevatedButton.icon(
                  //   onPressed: () => _go('/admin_sessions'),
                  //   label: const Text('Lịch tập thành viên'),
                  //   icon: const Icon(Icons.event_note),
                  // ),
                  // ElevatedButton.icon(
                  //   onPressed: () => _go('/health_overview'),
                  //   label: const Text('Sức khỏe thành viên'),
                  //   icon: const Icon(Icons.monitor_heart),
                  // ),
                  const Divider(),
                ],
                ElevatedButton.icon(
                  onPressed: _onLogout,
                  label: const Text('Đăng xuất'),
                  icon: const Icon(Icons.logout),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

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
                Text(
                  'Nhắc nhở',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 4),
            ..._reminders.map((text) => Text('• $text')),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (_) {
          setState(() {
            _currentPage = 1;
          });
          _loadActivityTypes();
        },
        decoration: InputDecoration(
          hintText: 'Tìm bài tập theo tên',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Xóa từ khóa',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _currentPage = 1;
                    });
                    _loadActivityTypes();
                  },
                ),
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }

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
                  _currentPage = 1;
                });
                _loadActivityTypes();
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.82,
      ),
      itemCount: _activityTypes.length,
      itemBuilder: (context, index) {
        ActivityType item = _activityTypes[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: item.hasValidImage
                    ? Image.file(File(item.image!), fit: BoxFit.cover)
                    : Container(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        child: Icon(
                          Helper.categoryIcon(item.categoryId),
                          size: 44,
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Helper.number(item.caloPerMinute)} calo/phút • ${item.intensity}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    ElevatedButton.icon(
                      onPressed: () => _onDetails(item.id!),
                      label: const Text('Chi tiết'),
                      icon: const Icon(Icons.info, size: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _loadActivityTypes();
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

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/details', arguments: id);
    await _loadData();
  }

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    await _loadData();
    _loadCategories();
    _loadActivityTypes();
  }

  void _go(String route) {
    Navigator.pop(context);
    _open(route);
  }

  void _onPlan() {
    if (_memberId == null) {
      showMessage(context, 'Vui lòng đăng nhập để dùng kế hoạch tập');
      return;
    }
    _open('/plan');
  }

  void _onLogin() async {
    Navigator.pop(context);
    var result = await Navigator.pushNamed(context, '/login');
    if (result == true) {
      await _loadData();
    }
  }

  void _onRegister() async {
    Navigator.pop(context);
    var result = await Navigator.pushNamed(context, "/register");
    if (result == true) {
      await _loadData();
    }
  }

  void _onLogout() async {
    Navigator.pop(context);
    await SessionHelper.delete();
    await _loadData();
  }
}
