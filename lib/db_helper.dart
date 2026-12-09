import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:health_app/helper.dart';

class DbHelper {
  DbHelper._init();
  static DbHelper instance = DbHelper._init();
  Database? _database;

  // Id cố định của dữ liệu mẫu
  static const String _adminId = 'member-admin';
  static const String _userId = 'member-user';
  static const String _adminProfileId = 'profile-admin';
  static const String _selfProfileId = 'profile-user-self';
  static const String _childProfileId = 'profile-user-child';

  Future<void> _createDb(Database db, int version) async {
    // --- Vai trò và tài khoản ---
    await db.execute("""
      CREATE TABLE role(
        id INT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      )""");
    await db.execute("""
      INSERT INTO role(id, name) VALUES
      (1, 'member'), (2, 'admin');
    """);
    await db.execute("""
      CREATE TABLE member(
        id TEXT NOT NULL PRIMARY KEY,
        roleId INT NOT NULL REFERENCES role(id),
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        givenName TEXT NOT NULL,
        surname TEXT NOT NULL,
        isVerified INT NOT NULL DEFAULT 1,
        otp TEXT,
        avatar TEXT
      );
    """);
    // Admin: admin@health.app / admin123. User mẫu: user@health.app / 123456
    await db.insert('member', {
      'id': _adminId,
      'roleId': 2,
      'email': 'admin@health.app',
      'password': BCrypt.hashpw('admin123', BCrypt.gensalt()),
      'givenName': 'Admin',
      'surname': 'System',
      'isVerified': 1,
    });

    // --- Hồ sơ sức khỏe ---
    await db.execute("""
      CREATE TABLE healthProfile(
        id TEXT NOT NULL PRIMARY KEY,
        memberId TEXT NOT NULL REFERENCES member(id),
        name TEXT NOT NULL,
        relationship TEXT NOT NULL,
        birthYear INT NOT NULL
      );
    """);
    int year = DateTime.now().year;
    await db.insert('healthProfile', {
      'id': _adminProfileId,
      'memberId': _adminId,
      'name': 'Admin System',
      'relationship': 'Bản thân',
      'birthYear': 1990,
    });

    // --- Thư viện bài tập ---
    await db.execute("""
      CREATE TABLE category(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      );
    """);
    await db.execute("""
      INSERT INTO category(id, name) VALUES
      (1, 'Cardio'), (2, 'Sức mạnh'), (3, 'Linh hoạt');
    """);
    await db.execute("""
      CREATE TABLE activityType(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryId INT NOT NULL REFERENCES category(id),
        name TEXT NOT NULL UNIQUE,
        caloPerMinute REAL NOT NULL,
        intensity TEXT NOT NULL,
        description TEXT NOT NULL,
        image TEXT,
        equipment TEXT,
        benefit TEXT,
        note TEXT
      );
    """);
    await db.execute("""
      INSERT INTO activityType(id, categoryId, name, caloPerMinute, intensity, description, equipment, benefit, note) VALUES
      (1, 1, 'Đi bộ', 4, 'Nhẹ', 'Đi bộ với tốc độ vừa phải, phù hợp mọi lứa tuổi.', 'Giày thể thao', 'Tốt cho tim mạch, ít gây chấn thương khớp', 'Nên đi đều đặn 30 phút mỗi ngày'),
      (2, 1, 'Chạy bộ', 10, 'Cao', 'Chạy với tốc độ đều, nhịp tim tăng rõ rệt.', 'Giày chạy bộ', 'Đốt nhiều calo, tăng sức bền', 'Khởi động kỹ để tránh chấn thương gối'),
      (3, 1, 'Đạp xe', 7, 'Vừa', 'Đạp xe ngoài trời hoặc xe đạp tập trong nhà.', 'Xe đạp, mũ bảo hiểm', 'Tốt cho chân và tim phổi', 'Luôn đội mũ bảo hiểm'),
      (4, 1, 'Bơi', 9, 'Cao', 'Bơi các kiểu bơi cơ bản, vận động toàn thân.', 'Đồ bơi, kính bơi', 'Ít chịu lực lên khớp, tập được nhiều nhóm cơ', NULL),
      (5, 1, 'Nhảy dây', 12, 'Cao', 'Nhảy dây theo nhịp, đốt calo rất nhanh.', 'Dây nhảy', 'Tăng sức bền, cải thiện phối hợp', 'Nghỉ giữa các hiệp 1 phút'),
      (6, 1, 'Aerobic', 8, 'Vừa', 'Các bài nhảy aerobic theo nhạc.', NULL, 'Đốt mỡ, tinh thần vui vẻ', NULL),
      (7, 2, 'Gym tạ', 6, 'Vừa', 'Tập với tạ đơn, tạ đòn hoặc máy tập.', 'Tạ, máy tập', 'Tăng cơ, tăng sức mạnh', 'Nên có người hướng dẫn khi mới tập'),
      (8, 2, 'Hít đất', 7, 'Vừa', 'Bài tập với trọng lượng cơ thể cho ngực, vai, tay.', NULL, 'Không cần dụng cụ, tập ở bất cứ đâu', 'Giữ lưng thẳng khi tập'),
      (9, 2, 'Plank', 4, 'Vừa', 'Giữ thân người thẳng, chống tay hoặc khuỷu tay.', 'Thảm tập', 'Tăng sức mạnh cơ bụng và cơ lõi', NULL),
      (10, 2, 'Squat', 6, 'Vừa', 'Ngồi xuống đứng lên, tập cơ đùi và mông.', NULL, 'Tăng sức mạnh chân', 'Đầu gối không vượt quá mũi chân'),
      (11, 3, 'Yoga', 3, 'Nhẹ', 'Các tư thế yoga kết hợp hơi thở.', 'Thảm yoga', 'Giảm căng thẳng, tăng độ dẻo dai', NULL),
      (12, 3, 'Giãn cơ', 2, 'Nhẹ', 'Các động tác kéo giãn sau khi tập.', NULL, 'Giảm đau mỏi cơ, hạn chế chấn thương', 'Giữ mỗi động tác 20 đến 30 giây'),
      (13, 3, 'Pilates', 4, 'Nhẹ', 'Bài tập kiểm soát cơ thể, tập trung cơ lõi.', 'Thảm tập', 'Cải thiện tư thế và sự thăng bằng', NULL);
    """);

    await _seedDefaultActivityImages(db);

    // --- Kế hoạch tập đang chọn ---
    await db.execute("""
      CREATE TABLE plan(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        activityTypeId INT NOT NULL REFERENCES activityType(id),
        minutes INT NOT NULL
      );
    """);

    // --- Buổi tập ---
    await db.execute("""
      CREATE TABLE status(
        id INT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      );
    """);
    await db.execute("""
      INSERT INTO status(id, name) VALUES
      (1, 'Chờ tập'), (2, 'Hoàn thành'), (3, 'Bỏ qua');
    """);
    await db.execute("""
      CREATE TABLE workoutSession(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        statusId INT NOT NULL REFERENCES status(id),
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        totalMinutes INT NOT NULL,
        totalCalories REAL NOT NULL,
        note TEXT
      );
    """);
    await db.execute("""
      CREATE TABLE workoutSessionDetail(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sessionId INT NOT NULL REFERENCES workoutSession(id),
        activityTypeId INT NOT NULL REFERENCES activityType(id),
        minutes INT NOT NULL,
        calories REAL NOT NULL
      );
    """);

    // --- Chỉ số cơ thể và mục tiêu cân nặng ---
    await db.execute("""
      CREATE TABLE bodyMetric(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL,
        heartRate INT,
        systolic INT,
        diastolic INT,
        note TEXT
      );
    """);
    await db.execute("""
      CREATE TABLE goal(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        startWeight REAL NOT NULL,
        targetWeight REAL NOT NULL,
        createdDate TEXT NOT NULL
      );
    """);

    //await _seedSampleData(db);
  }

  /// Chép một file ảnh từ thư mục assets sang thư mục tài liệu riêng của app.
  Future<String?> _copyAssetToAppDir(String assetPath, String fileName) async {
    try {
      final byteData = await rootBundle.load(assetPath);
      final dir = await getApplicationDocumentsDirectory();
      final file = File(join(dir.path, fileName));
      await file.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
      );
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _seedDefaultActivityImages(Database db) async {
    for (int id = 1; id <= 13; id++) {
      String? savedPath = await _copyAssetToAppDir(
        'assets/images/$id.jpg',
        'seed_activity_$id.jpg',
      );
      if (savedPath != null) {
        await db.update(
          'activityType',
          {'image': savedPath},
          where: r"id = ? AND (image IS NULL OR image = '')",
          whereArgs: [id],
        );
      }
    }
  }

  Future<void> _seedSampleData(Database db) async {
    var metrics = [
      {
        'daysAgo': 14,
        'time': '07:00',
        'weight': 80.0,
        'heartRate': 84,
        'systolic': 132,
        'diastolic': 85,
        'note': 'Huyết áp hơi cao trước khi bắt đầu tập luyện',
      },
      {
        'daysAgo': 7,
        'time': '07:10',
        'weight': 78.0,
        'heartRate': 76,
        'systolic': 124,
        'diastolic': 80,
        'note': null,
      },
      {
        'daysAgo': 2,
        'time': '06:50',
        'weight': 76.0,
        'heartRate': 72,
        'systolic': 118,
        'diastolic': 76,
        'note': 'Đo buổi sáng sau khi thức dậy',
      },
    ];
    for (var m in metrics) {
      await db.insert('bodyMetric', {
        'profileId': _selfProfileId,
        'date': Helper.daysAgo(m['daysAgo'] as int),
        'time': m['time'],
        'weight': m['weight'],
        'height': 170.0,
        'heartRate': m['heartRate'],
        'systolic': m['systolic'],
        'diastolic': m['diastolic'],
        'note': m['note'],
      });
    }
    await db.insert('goal', {
      'profileId': _selfProfileId,
      'startWeight': 80.0,
      'targetWeight': 72.0,
      'createdDate': Helper.daysAgo(14),
    });

    await _seedSession(db, 1, '18:00', 'Chạy bộ buổi tối', [
      [2, 30],
      [12, 10],
    ]);
    await _seedSession(db, 3, '06:30', 'Đạp xe buổi sáng', [
      [3, 45],
    ]);
    await _seedSession(db, 5, '19:15', null, [
      [11, 30],
      [9, 15],
    ]);
  }

  Future<void> _seedSession(
    Database db,
    int daysAgo,
    String time,
    String? note,
    List<List<int>> items,
  ) async {
    int totalMinutes = 0;
    double totalCalories = 0;
    List details = [];
    for (List<int> item in items) {
      var rows = await db.query(
        'activityType',
        columns: ['caloPerMinute'],
        where: 'id = ?',
        whereArgs: [item[0]],
      );
      double calo = (rows.first['caloPerMinute'] as num).toDouble() * item[1];
      totalMinutes += item[1];
      totalCalories += calo;
      details.add({
        'activityTypeId': item[0],
        'minutes': item[1],
        'calories': calo,
      });
    }
    int sessionId = await db.insert('workoutSession', {
      'profileId': _selfProfileId,
      'statusId': 2,
      'date': Helper.daysAgo(daysAgo),
      'time': time,
      'totalMinutes': totalMinutes,
      'totalCalories': totalCalories,
      'note': note,
    });
    for (var detail in details) {
      await db.insert('workoutSessionDetail', {
        'sessionId': sessionId,
        ...detail,
      });
    }
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), "healthApp9.db");
    return await openDatabase(
      path,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDb,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE activityType ADD COLUMN image TEXT');
        }
        if (oldVersion < 3) {
          await _seedDefaultActivityImages(db);
        }
      },
    );
  }

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }
}
