import 'package:bcrypt/bcrypt.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Tạo và mở database SQLite (giống mẫu: một singleton dùng chung).
class DbHelper {
  DbHelper._init();
  static DbHelper instance = DbHelper._init();
  Database? _database;

  // Tạo toàn bộ bảng + dữ liệu mẫu ở lần chạy đầu tiên.
  Future<void> _createDb(Database db, int version) async {
    // --- Giữ từ mẫu: role + member ---
    await db.execute("""
      CREATE TABLE role(
        id INT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      )""");
    await db.execute("""
      INSERT INTO role(id, name) VALUES
      (238742743, 'member'), (23479827, 'admin');
    """);
    await db.execute("""
      CREATE TABLE member(
        id TEXT NOT NULL PRIMARY KEY,
        roleId INT NOT NULL REFERENCES role(id),
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        givenName TEXT NOT NULL,
        surname TEXT NOT NULL
      );
    """);
    // Tài khoản admin có sẵn để đăng nhập thử: admin@health.app / admin123
    await db.insert('member', {
      'id': 'admin00000000000000000000000000ab',
      'roleId': 23479827,
      'email': 'admin@health.app',
      'password': BCrypt.hashpw('admin123', BCrypt.gensalt()),
      'givenName': 'Admin',
      'surname': 'System',
    });

    // --- Hồ sơ sức khỏe: một tài khoản quản lý được nhiều người (bản thân, người thân) ---
    await db.execute("""
      CREATE TABLE healthProfile(
        id TEXT NOT NULL PRIMARY KEY,
        memberId TEXT NOT NULL REFERENCES member(id),
        name TEXT NOT NULL,
        relationship TEXT NOT NULL,
        birthYear INT NOT NULL
      );
    """);
    await db.insert('healthProfile', {
      'id': 'profile00000000000000000000000000a',
      'memberId': 'admin00000000000000000000000000ab',
      'name': 'Admin System',
      'relationship': 'Bản thân',
      'birthYear': 1990,
    });

    // --- Thư viện bài tập (giống category + bike của mẫu) ---
    await db.execute("""
      CREATE TABLE category(
        id INT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      );
    """);
    await db.execute("""
      INSERT INTO category(id, name) VALUES
      (1, 'Cardio'), (2, 'Sức mạnh'), (3, 'Linh hoạt');
    """);
    // Các cột equipment, benefit, note cho phép NULL (giống frame, fork... của bike)
    await db.execute("""
      CREATE TABLE activityType(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        categoryId INT NOT NULL REFERENCES category(id),
        name TEXT NOT NULL UNIQUE,
        caloPerMinute REAL NOT NULL,
        intensity TEXT NOT NULL,
        description TEXT NOT NULL,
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

    // --- Kế hoạch hôm nay (giống cart của mẫu) ---
    await db.execute("""
      CREATE TABLE plan(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        activityTypeId INT NOT NULL REFERENCES activityType(id),
        minutes INT NOT NULL
      );
    """);

    // --- Nhật ký tập luyện (giống invoice của mẫu) ---
    await db.execute("""
      CREATE TABLE activityLog(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        activityTypeId INT NOT NULL REFERENCES activityType(id),
        date TEXT NOT NULL,
        minutes INT NOT NULL
      );
    """);

    // --- Lịch tập + trạng thái (giống invoice + status của mẫu) ---
    await db.execute("""
      CREATE TABLE status(
        id INT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL UNIQUE
      );
    """);
    await db.execute("""
      INSERT INTO status(id, name) VALUES
      (1, 'Chờ tập'), (2, 'Đã hoàn thành'), (3, 'Bỏ qua');
    """);
    await db.execute("""
      CREATE TABLE schedule(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        activityTypeId INT NOT NULL REFERENCES activityType(id),
        statusId INT NOT NULL REFERENCES status(id),
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        minutes INT NOT NULL
      );
    """);

    // --- Chỉ số cơ thể ---
    await db.execute("""
      CREATE TABLE bodyMetric(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        date TEXT NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL
      );
    """);

    // --- Mục tiêu cân nặng ---
    await db.execute("""
      CREATE TABLE goal(
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        profileId TEXT NOT NULL REFERENCES healthProfile(id),
        startWeight REAL NOT NULL,
        targetWeight REAL NOT NULL,
        createdDate TEXT NOT NULL
      );
    """);
  }

  Future<Database> _initDb() async {
    // Đổi tên file so với bản cũ vì cấu trúc bảng đã thay đổi (bản rút gọn).
    String path = join(await getDatabasesPath(), "healthApp4.db");
    return await openDatabase(path, version: 1, onCreate: _createDb);
  }

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }
}
