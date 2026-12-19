import '../models/course.dart';
import '../models/semester.dart';

import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

/// Repository untuk operasi CRUD data semester dan mata kuliah di SQLite.
///
/// Memisahkan detail query SQLite dari Provider agar logika state management
/// tetap bersih dan mudah diuji.
class StudyRepository {
  final DatabaseHelper _dbHelper;

  StudyRepository({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  /// Mengganti database lokal saat akun pengguna berubah.
  Future<void> switchAccount(String? uid) => _dbHelper.switchAccount(uid);

  Future<T> transaction<T>(
    Future<T> Function(Transaction transaction) action,
  ) async {
    final db = await _dbHelper.database;
    return db.transaction(action);
  }

  /// Mengambil seluruh semester beserta daftar mata kuliahnya, diurutkan
  /// berdasarkan `order_index` lalu `id`.
  Future<List<Semester>> getAllSemestersWithCourses() async {
    final db = await _dbHelper.database;

    final semesterMaps = await db.query(
      DatabaseHelper.tableSemesters,
      orderBy: 'order_index ASC, id ASC',
    );

    final courseMaps = await db.query(
      DatabaseHelper.tableCourses,
      orderBy: 'id ASC',
    );

    final coursesBySemester = <int, List<Course>>{};
    for (final map in courseMaps) {
      final course = Course.fromMap(map);
      coursesBySemester.putIfAbsent(course.semesterId, () => []).add(course);
    }

    return semesterMaps.map((map) {
      final id = map['id'] as int;
      return Semester.fromMap(map, courses: coursesBySemester[id] ?? const []);
    }).toList();
  }

  /// Mengecek apakah nama semester sudah digunakan (tidak peka huruf besar/kecil).
  Future<bool> isSemesterNameExists(String name, {int? excludeId}) async {
    final db = await _dbHelper.database;
    final normalized = name.trim().toLowerCase();

    final rows = await db.query(
      DatabaseHelper.tableSemesters,
      columns: ['id'],
      where: excludeId == null
          ? 'LOWER(TRIM(name)) = ?'
          : 'LOWER(TRIM(name)) = ? AND id != ?',
      whereArgs: excludeId == null ? [normalized] : [normalized, excludeId],
      limit: 1,
    );

    return rows.isNotEmpty;
  }

  /// Menambahkan semester baru ke database dan mengembalikan objek dengan `id`.
  Future<Semester> insertSemester(
    Semester semester, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _dbHelper.database;
    final id = await db.insert(
      DatabaseHelper.tableSemesters,
      semester.toMap()..remove('id'),
    );
    return semester.copyWith(id: id);
  }

  /// Memperbarui data semester yang sudah ada berdasarkan `id`.
  Future<int> updateSemester(Semester semester) async {
    if (semester.id == null) {
      throw ArgumentError('ID semester wajib ada saat memperbarui.');
    }
    final db = await _dbHelper.database;
    return db.update(
      DatabaseHelper.tableSemesters,
      semester.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [semester.id],
    );
  }

  /// Menghapus semester beserta seluruh mata kuliahnya (via ON DELETE CASCADE).
  Future<int> deleteSemester(int semesterId) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableSemesters,
      where: 'id = ?',
      whereArgs: [semesterId],
    );
  }

  /// Menambahkan mata kuliah baru ke database dan mengembalikan objek dengan `id`.
  Future<Course> insertCourse(
    Course course, {
    DatabaseExecutor? executor,
  }) async {
    final db = executor ?? await _dbHelper.database;
    final id = await db.insert(
      DatabaseHelper.tableCourses,
      course.toMap()..remove('id'),
    );
    return course.copyWith(id: id);
  }

  /// Memperbarui data mata kuliah berdasarkan `id`.
  Future<int> updateCourse(Course course) async {
    if (course.id == null) {
      throw ArgumentError('ID mata kuliah wajib ada saat memperbarui.');
    }
    final db = await _dbHelper.database;
    return db.update(
      DatabaseHelper.tableCourses,
      course.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  /// Menghapus satu mata kuliah berdasarkan `id`.
  Future<int> deleteCourse(int courseId) async {
    final db = await _dbHelper.database;
    return db.delete(
      DatabaseHelper.tableCourses,
      where: 'id = ?',
      whereArgs: [courseId],
    );
  }
}
