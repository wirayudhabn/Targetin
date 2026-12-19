import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Pengelola koneksi dan skema database SQLite lokal menggunakan sqflite.
///
/// Menyediakan dua tabel utama: `semesters` dan `courses` dengan relasi
/// `semester_id` serta `ON DELETE CASCADE` agar penghapusan semester
/// otomatis menghapus seluruh mata kuliah di dalamnya.
class DatabaseHelper {
  static const String databaseName = 'kalkulator_ipk.db';
  static const int databaseVersion = 1;

  static const String tableSemesters = 'semesters';
  static const String tableCourses = 'courses';

  /// Instance singleton untuk penggunaan normal di aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._internal();

  final DatabaseFactory? _customFactory;
  final String? _customPath;
  String _activeDatabaseName = databaseName;
  Database? _database;
  Future<void> _switchQueue = Future<void>.value();

  /// Menentukan nama file database berdasarkan `uid` akun.
  /// Mode tamu (`uid == null`) memakai database lama (`kalkulator_ipk.db`).
  static String databaseNameForAccount(String? uid) {
    if (uid == null || uid.trim().isEmpty) {
      return databaseName;
    }
    final safeUid = uid.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return 'targetin_$safeUid.db';
  }

  /// Mengganti koneksi database lokal sesuai akun yang aktif.
  Future<void> switchAccount(String? uid) async {
    final operation = _switchQueue.then((_) async {
      final nextName = databaseNameForAccount(uid);
      if (_activeDatabaseName == nextName) return;
      await close();
      _activeDatabaseName = nextName;
    });
    _switchQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    await operation;
  }

  DatabaseHelper._internal() : _customFactory = null, _customPath = null;

  /// Konstruktor khusus untuk pengujian (misalnya memakai database in-memory).
  DatabaseHelper.forTesting({
    required DatabaseFactory databaseFactory,
    String path = inMemoryDatabasePath,
  }) : _customFactory = databaseFactory,
       _customPath = path;

  /// Mengambil instance database yang sudah terbuka, atau membukanya jika belum.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final factory = _customFactory;
    if (factory != null) {
      return factory.openDatabase(
        _customPath ?? inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: databaseVersion,
          onConfigure: _onConfigure,
          onCreate: _onCreate,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _activeDatabaseName);

    return openDatabase(
      path,
      version: databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  /// Mengaktifkan foreign key SQLite agar ON DELETE CASCADE berjalan.
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Membuat tabel `semesters` dan `courses` saat database pertama kali dibuat.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableSemesters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        order_index INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCourses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        semester_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        credits INTEGER NOT NULL,
        grade TEXT NOT NULL,
        FOREIGN KEY (semester_id) REFERENCES $tableSemesters (id) ON DELETE CASCADE
      )
    ''');
  }

  /// Menutup koneksi database (berguna saat pengujian selesai).
  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
