import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/study_repository.dart';
import '../models/course.dart';
import '../models/semester.dart';
import '../services/bulk_import_service.dart';
import '../services/gpa_calculator.dart';
import '../services/grading_rules.dart';
import '../services/input_validator.dart';

/// State management utama berbasis ChangeNotifier (Provider) untuk data
/// semester, mata kuliah, perhitungan IPS/IPK, dan status UI.
class StudyProvider extends ChangeNotifier {
  static const String _targetIpkKeyPrefix = 'target_ipk';
  static const double defaultTargetIpk = 3.50;

  final StudyRepository _repository;

  List<Semester> _semesters = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _targetIpk = defaultTargetIpk;

  String? _activeUid;
  bool _hasSyncedAccount = false;
  int _loadGeneration = 0;

  StudyProvider({StudyRepository? repository})
    : _repository = repository ?? StudyRepository();

  /// Memastikan data yang dimuat berasal dari database lokal milik akun aktif.
  Future<void> syncAccount(String? uid) async {
    if (_hasSyncedAccount && _activeUid == uid) return;

    final generation = ++_loadGeneration;
    _activeUid = uid;
    _semesters = [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.switchAccount(uid);
      if (generation != _loadGeneration) return;
      _hasSyncedAccount = true;
      await _loadSemesters(generation);
    } catch (e) {
      if (generation != _loadGeneration) return;
      _hasSyncedAccount = false;
      _errorMessage = 'Gagal memuat data studi: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Daftar seluruh semester beserta mata kuliahnya (read-only).
  UnmodifiableListView<Semester> get semesters =>
      UnmodifiableListView(_semesters);

  /// Status sedang memuat data dari database.
  bool get isLoading => _isLoading;

  /// Pesan error jika pemuatan atau operasi database gagal.
  String? get errorMessage => _errorMessage;

  /// Bernilai true jika sedang ada error.
  bool get hasError => _errorMessage != null;

  /// Bernilai true jika belum ada data semester sama sekali.
  bool get isEmpty => _semesters.isEmpty;

  /// IPK kumulatif dari seluruh mata kuliah semua semester (null jika 0 SKS).
  double? get ipk => GpaCalculator.calculateIpk(_semesters);

  /// Target IPK pribadi pengguna (disimpan di shared_preferences per akun).
  double get targetIpk => _targetIpk;

  /// Rasio pencapaian IPK saat ini terhadap [targetIpk] dalam rentang 0.0 - 1.0.
  double get targetIpkProgress {
    final current = ipk;
    if (current == null || _targetIpk <= 0) return 0.0;
    return (current / _targetIpk).clamp(0.0, 1.0);
  }

  /// Menyimpan target IPK pribadi baru ke shared_preferences.
  Future<void> setTargetIpk(double value) async {
    final previousTarget = _targetIpk;
    final clamped = value.clamp(0.0, GradingRules.maxIps);
    _targetIpk = double.parse(
      clamped.toStringAsFixed(GradingRules.decimalPlaces),
    );
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setDouble(_targetIpkKey(), _targetIpk);
      if (!saved) {
        throw Exception('SharedPreferences gagal menyimpan target.');
      }
    } catch (e) {
      _targetIpk = previousTarget;
      notifyListeners();
      throw Exception('Gagal menyimpan target IPK: $e');
    }
  }

  String _targetIpkKey() {
    final uid = _activeUid;
    if (uid == null || uid.trim().isEmpty) return _targetIpkKeyPrefix;
    return '${_targetIpkKeyPrefix}_$uid';
  }

  /// Total SKS kumulatif dari seluruh semester.
  int get totalCredits => GpaCalculator.calculateCumulativeCredits(_semesters);

  /// Menghitung IPS untuk satu semester tertentu (null jika semester kosong).
  double? getIpsForSemester(Semester semester) =>
      GpaCalculator.calculateIps(semester.courses);

  /// Menghitung total SKS untuk satu semester tertentu.
  int getCreditsForSemester(Semester semester) =>
      GpaCalculator.calculateTotalCredits(semester.courses);

  /// Mengambil IPS dari semester terakhir yang memiliki mata kuliah.
  double? get latestSemesterIps {
    for (var i = _semesters.length - 1; i >= 0; i--) {
      final ips = getIpsForSemester(_semesters[i]);
      if (ips != null) return ips;
    }
    return null;
  }

  /// Selisih IPS semester terakhir dibanding semester sebelumnya yang berisi
  /// mata kuliah (positif = naik, negatif = turun, null jika < 2 semester).
  double? get ipsTrend {
    final ipsList = <double>[];
    for (final semester in _semesters) {
      final ips = getIpsForSemester(semester);
      if (ips != null) ipsList.add(ips);
    }
    if (ipsList.length < 2) return null;
    final latest = ipsList[ipsList.length - 1];
    final previous = ipsList[ipsList.length - 2];
    return double.parse((latest - previous).toStringAsFixed(2));
  }

  /// Batas SKS semester berikutnya berdasarkan IPS semester terakhir.
  int? get nextSemesterMaxCredits {
    final latestIps = latestSemesterIps;
    if (latestIps == null) return null;
    return GpaCalculator.getMaxCredits(latestIps);
  }

  /// Memuat seluruh data semester dan mata kuliah dari SQLite.
  Future<void> loadSemesters() async {
    final generation = ++_loadGeneration;
    await _loadSemesters(generation);
  }

  /// Memuat ulang dengan sinkronisasi akun bila proses sebelumnya gagal.
  Future<void> retryLoad() async {
    if (!_hasSyncedAccount) {
      await syncAccount(_activeUid);
      return;
    }
    await loadSemesters();
  }

  Future<void> _loadSemesters(int generation) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final semesters = await _repository.getAllSemestersWithCourses();
      if (generation != _loadGeneration) return;
      _semesters = semesters;
      _hasSyncedAccount = true;
      try {
        final prefs = await SharedPreferences.getInstance();
        final savedTarget = prefs.getDouble(_targetIpkKey());
        if (savedTarget != null) {
          _targetIpk = savedTarget.clamp(0.0, GradingRules.maxIps);
        } else {
          _targetIpk = defaultTargetIpk;
        }
      } catch (_) {
        // Tetap pakai target default bila SharedPreferences belum siap.
      }
    } catch (e) {
      if (generation != _loadGeneration) return;
      _hasSyncedAccount = false;
      _errorMessage = 'Gagal memuat data studi: $e';
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Menambahkan semester baru setelah memvalidasi nama dan keunikannya.
  Future<Semester> addSemester(String name) async {
    final trimmedName = name.trim();
    final validationError = InputValidator.validateSemesterName(
      trimmedName,
      existingNames: _semesters.map((s) => s.name),
    );
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    final existsInDb = await _repository.isSemesterNameExists(trimmedName);
    if (existsInDb) {
      throw ArgumentError('Nama semester sudah ada, gunakan nama lain.');
    }

    final nextOrder = _semesters.isEmpty
        ? 1
        : _semesters.map((s) => s.orderIndex).reduce((a, b) => a > b ? a : b) +
              1;

    final inserted = await _repository.insertSemester(
      Semester(name: trimmedName, orderIndex: nextOrder),
    );
    await _reloadWithoutLoadingSpinner();
    return inserted;
  }

  /// Memperbarui nama semester yang sudah ada.
  Future<void> updateSemester(Semester semester, String newName) async {
    final trimmedName = newName.trim();
    final validationError = InputValidator.validateSemesterName(
      trimmedName,
      existingNames: _semesters.map((s) => s.name),
      currentName: semester.name,
    );
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    final existsInDb = await _repository.isSemesterNameExists(
      trimmedName,
      excludeId: semester.id,
    );
    if (existsInDb) {
      throw ArgumentError('Nama semester sudah ada, gunakan nama lain.');
    }

    await _repository.updateSemester(semester.copyWith(name: trimmedName));
    await _reloadWithoutLoadingSpinner();
  }

  /// Menghapus semester beserta seluruh mata kuliahnya.
  Future<void> deleteSemester(int semesterId) async {
    await _repository.deleteSemester(semesterId);
    await _reloadWithoutLoadingSpinner();
  }

  /// Memulihkan semester beserta mata kuliahnya (untuk aksi Undo).
  Future<void> restoreSemester(Semester semester) async {
    await _repository.transaction((transaction) async {
      final restored = await _repository.insertSemester(
        Semester(name: semester.name, orderIndex: semester.orderIndex),
        executor: transaction,
      );
      final newSemesterId = restored.id!;
      for (final course in semester.courses) {
        await _repository.insertCourse(
          Course(
            semesterId: newSemesterId,
            name: course.name,
            credits: course.credits,
            grade: course.grade,
          ),
          executor: transaction,
        );
      }
    });
    await _reloadWithoutLoadingSpinner();
  }

  /// Menambahkan mata kuliah baru ke dalam semester tertentu.
  Future<Course> addCourse({
    required int semesterId,
    required String name,
    required int credits,
    required String grade,
  }) async {
    _validateCourseFields(name: name, credits: credits, grade: grade);

    final inserted = await _repository.insertCourse(
      Course(
        semesterId: semesterId,
        name: name.trim(),
        credits: credits,
        grade: grade,
      ),
    );
    await _reloadWithoutLoadingSpinner();
    return inserted;
  }

  /// Memperbarui data mata kuliah yang sudah ada.
  Future<void> updateCourse(Course course) async {
    _validateCourseFields(
      name: course.name,
      credits: course.credits,
      grade: course.grade,
    );

    await _repository.updateCourse(course.copyWith(name: course.name.trim()));
    await _reloadWithoutLoadingSpinner();
  }

  /// Menghapus satu mata kuliah berdasarkan ID.
  Future<void> deleteCourse(int courseId) async {
    await _repository.deleteCourse(courseId);
    await _reloadWithoutLoadingSpinner();
  }

  /// Menambahkan banyak semester sekaligus; nama yang sudah ada dilewati.
  /// Mengembalikan jumlah semester baru yang berhasil dibuat.
  Future<int> addMultipleSemesters(List<String> names) async {
    final createdCount = await _repository.transaction((transaction) async {
      var count = 0;
      for (final rawName in names) {
        final trimmed = rawName.trim();
        final exists = _semesters.any(
          (s) => s.name.toLowerCase() == trimmed.toLowerCase(),
        );
        if (trimmed.isEmpty || exists) continue;
        await _repository.insertSemester(
          Semester(name: trimmed, orderIndex: _semesters.length + count),
          executor: transaction,
        );
        count++;
      }
      return count;
    });
    if (createdCount > 0) {
      await _reloadWithoutLoadingSpinner();
    }
    return createdCount;
  }

  /// Menambahkan banyak mata kuliah sekaligus ke satu semester tertentu.
  Future<int> addMultipleCourses({
    required int semesterId,
    required List<ParsedCourseLine> courses,
  }) async {
    final createdCount = await _repository.transaction((transaction) async {
      var count = 0;
      for (final item in courses) {
        await _repository.insertCourse(
          Course(
            semesterId: semesterId,
            name: item.name,
            credits: item.credits,
            grade: item.grade,
          ),
          executor: transaction,
        );
        count++;
      }
      return count;
    });
    if (createdCount > 0) {
      await _reloadWithoutLoadingSpinner();
    }
    return createdCount;
  }

  /// Mengimpor banyak baris dari CSV (membuat semester otomatis jika belum ada).
  Future<int> importFromCsv(List<ParsedCsvCourseLine> rows) async {
    final semesterIdsByLowerName = <String, int>{
      for (final s in _semesters)
        if (s.id != null) s.name.toLowerCase(): s.id!,
    };

    final importedCourses = await _repository.transaction((transaction) async {
      var count = 0;
      var orderCursor = _semesters.length;

      for (final row in rows) {
        final key = row.semesterName.toLowerCase();
        var semesterId = semesterIdsByLowerName[key];
        if (semesterId == null) {
          final created = await _repository.insertSemester(
            Semester(name: row.semesterName, orderIndex: orderCursor++),
            executor: transaction,
          );
          semesterId = created.id!;
          semesterIdsByLowerName[key] = semesterId;
        }

        if (row.courseName.isNotEmpty &&
            row.credits > 0 &&
            row.grade.isNotEmpty) {
          await _repository.insertCourse(
            Course(
              semesterId: semesterId,
              name: row.courseName,
              credits: row.credits,
              grade: row.grade,
            ),
            executor: transaction,
          );
          count++;
        }
      }
      return count;
    });

    await _reloadWithoutLoadingSpinner();
    return importedCourses;
  }

  /// Menjalankan simulasi target IPK semester depan menggunakan [GpaCalculator].
  TargetSimulationResult simulateTarget({
    required double targetIpk,
    required int nextSemesterCredits,
  }) {
    final targetError = InputValidator.validateTargetIpk(targetIpk);
    if (targetError != null) {
      throw ArgumentError(targetError);
    }
    if (nextSemesterCredits <= 0) {
      throw ArgumentError('SKS semester depan harus lebih dari 0.');
    }

    return GpaCalculator.simulateTargetIps(
      currentIpk: ipk ?? 0.0,
      completedCredits: totalCredits,
      targetIpk: targetIpk,
      nextSemesterCredits: nextSemesterCredits,
    );
  }

  void _validateCourseFields({
    required String name,
    required int credits,
    required String grade,
  }) {
    final nameError = InputValidator.validateCourseName(name);
    if (nameError != null) throw ArgumentError(nameError);

    final creditsError = InputValidator.validateCredits(credits);
    if (creditsError != null) throw ArgumentError(creditsError);

    final gradeError = InputValidator.validateGrade(grade);
    if (gradeError != null) throw ArgumentError(gradeError);
  }

  Future<void> _reloadWithoutLoadingSpinner() async {
    _errorMessage = null;
    _semesters = await _repository.getAllSemestersWithCourses();
    notifyListeners();
  }
}
