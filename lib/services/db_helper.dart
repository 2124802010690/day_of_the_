import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:typed_data'; 
import '../models/event.dart';
import '../models/person.dart';
import '../models/user_model.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'days.db');

    // kiểm tra có tồn tại chưa
    final exists = await databaseExists(path);
    if (!exists) {
      try {
        // tạo thư mục
        await Directory(dirname(path)).create(recursive: true);

        // copy từ assets
        ByteData data = await rootBundle.load("assets/db/days.db");
        List<int> bytes =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

        await File(path).writeAsBytes(bytes, flush: true);
        print("✅ DB copied from assets");
      } catch (e) {
        print("❌ Lỗi copy DB: $e");
      }
    } else {
      print("ℹ️ DB đã tồn tại, dùng lại");
    }
  return await openDatabase(
    path,
    version: 2, // <-- Tăng version lên 2
    onCreate: (db, version) async {
      // Logic tạo bảng khi database mới
      // ... (Đảm bảo có CREATE TABLE USER đầy đủ)
    },
    onUpgrade: _onUpgrade, // <-- Thêm hàm nâng cấp
  );
 
  }
Future<void> _onUpgrade(
    Database db, int oldVersion, int newVersion) async {
  // Chỉ chạy migration nếu version cũ nhỏ hơn version mới (2)
  if (oldVersion < 2) {
    try {
      // Thêm cột avatar
      await db.execute("ALTER TABLE USER ADD COLUMN avatar TEXT;");
      print("✅ Migration: Đã thêm cột avatar vào bảng USER.");
    } catch (e) {
      print("❌ Lỗi Migration (avatar): $e");
    }
  }
  // Nếu sau này có thay đổi lần 2, sẽ thêm if (oldVersion < 3)
}
  Future<List<Person>> getPersons() async {
  final db = await database;
  final maps = await db.query('PERSON', orderBy: 'full_name');
  return maps.map((e) => Person.fromMap(e)).toList();
}

Future<List<Person>> getPeopleByEventId(int eventId) async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.rawQuery('''
    SELECT 
      P.person_id, 
      P.full_name, 
      P.birth_date, 
      P.death_date, 
      P.biography, 
      P.image_url,
      -- ⚠️ BỔ SUNG CÁC CỘT THIẾU ⚠️
      P.birth_place, 
      P.death_place, 
      P.nationality, 
      P.notable_works,
      -- ---------------------------
      PE.role
    FROM PERSON AS P
    INNER JOIN PERSON_EVENT AS PE ON P.person_id = PE.person_id
    WHERE PE.event_id = ?
  ''', [eventId]);

  return List.generate(maps.length, (i) {
    return Person.fromMap(maps[i]);
  });
}

  /// ✅ Trả về List<Event>
  Future<List<Event>> getEvents() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query("EVENT");

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

// ---------------- USER METHODS ----------------

  static const String userTable = 'USER';

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert(userTable, user.toMap());
  }

  /// Đăng ký user (return id hoặc -1 nếu email đã tồn tại)
  Future<int> registerUser(User user) async {
    final db = await database;
    try {
      final id = await db.insert(userTable, user.toMap());
      return id;
    } on DatabaseException catch (e) {
      // Nếu email hoặc username đã tồn tại (UNIQUE constraint failed)
      if (e.toString().contains("UNIQUE")) {
        return -1; 
      }
      rethrow;
    }
  }

  /// Đăng nhập bằng email + password (password_hash)
  Future<User?> loginUser(String email, String passwordHash) async {
    final db = await database;
    final res = await db.query(
      userTable,
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, passwordHash],
    );
    if (res.isNotEmpty) {
      return User.fromMap(res.first);
    }
    return null;
  }

  /// Lấy user theo id
  Future<User?> getUserById(int userId) async {
    final db = await database;
    final res = await db.query(
      userTable,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (res.isNotEmpty) {
      return User.fromMap(res.first);
    }
    return null;
  }

  /// Cập nhật thông tin user
  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      userTable,
      user.toMap(),
      where: 'user_id = ?',
      whereArgs: [user.userId],
    );
  }

  /// Đổi mật khẩu (check oldPass trước)
 Future<int> updateUserPassword(int userId, String newPasswordHash) async {
  final db = await database;
  return await db.update(
    userTable,
    {'password_hash': newPasswordHash},
    where: 'user_id = ?',
    whereArgs: [userId],
  );
}
// Kiểm tra sự kiện có nằm trong danh sách yêu thích không
Future<bool> isFavorite(int userId, int eventId) async {
  final db = await database;
  final res = await db.query(
    'FAVORITE', // ✅ đúng tên bảng
    where: 'user_id = ? AND event_id = ?',
    whereArgs: [userId, eventId],
  );
  return res.isNotEmpty;
}

// Thêm sự kiện vào danh sách yêu thích
Future<void> addFavorite(int userId, int eventId) async {
  final db = await database;
  await db.insert(
    'FAVORITE', // ✅ đúng tên bảng
    {
      'user_id': userId, // ✅ đúng tên cột
      'event_id': eventId,
    },
    conflictAlgorithm: ConflictAlgorithm.ignore, // tránh lỗi UNIQUE
  );
}

// Xóa khỏi danh sách yêu thích
Future<void> removeFavorite(int userId, int eventId) async {
  final db = await database;
  await db.delete(
    'FAVORITE', // ✅ đúng tên bảng
    where: 'user_id = ? AND event_id = ?',
    whereArgs: [userId, eventId],
  );
}

// Lấy danh sách sự kiện yêu thích
Future<List<Event>> getFavoriteEvents(int userId) async {
  final db = await database;
  final result = await db.rawQuery('''
    SELECT e.* FROM EVENT e
    JOIN FAVORITE f ON e.event_id = f.event_id
    WHERE f.user_id = ?
  ''', [userId]);

  return result.map((e) => Event.fromMap(e)).toList();
}

}
