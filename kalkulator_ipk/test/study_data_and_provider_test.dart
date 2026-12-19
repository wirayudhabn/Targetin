import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/data/database_helper.dart';
import 'package:kalkulator_ipk/data/study_repository.dart';
import 'package:kalkulator_ipk/models/course.dart';
import 'package:kalkulator_ipk/models/semester.dart';
import 'package:kalkulator_ipk/providers/study_provider.dart';
import 'package:kalkulator_ipk/services/gpa_calculator.dart';
import 'package:kalkulator_ipk/services/input_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FailingRepository extends StudyRepository {
  @override
  Future<List<Semester>> getAllSemestersWithCourses() async {
    throw Exception('Simulasi gagal membaca database');
  }
}

class _DelayedRepository extends StudyRepository {
  final Completer<void> loadGate = Completer<void>();

  _DelayedRepository({required super.dbHelper});

  @override
  Future<void> switchAccount(String? uid) async {}

  @override
  Future<List<Semester>> getAllSemestersWithCourses() async {
    await loadGate.future;
    return const [
      Semester(id: 1, name: 'Semester Akun', orderIndex: 1, courses: []),
    ];
  }
}

class _RetryRepository extends StudyRepository {
  bool shouldFailSwitch = true;

  _RetryRepository({required super.dbHelper});

  @override
  Future<void> switchAccount(String? uid) async {
    if (shouldFailSwitch) {
      shouldFailSwitch = false;
      throw Exception('Gagal mengganti database');
    }
  }

  @override
  Future<List<Semester>> getAllSemestersWithCourses() async => const [
    Semester(id: 1, name: 'Semester Setelah Retry', orderIndex: 1, courses: []),
  ];
}

void main() {
  sqfliteFfiInit();

  group('StudyRepository & DatabaseHelper (sqflite)', () {
    late DatabaseHelper dbHelper;
    late StudyRepository repository;

    setUp(() {
      dbHelper = DatabaseHelper.forTesting(
        databaseFactory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      repository = StudyRepository(dbHelper: dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('CRUD semester dan mata kuliah berjalan dengan benar', () async {
      final sem = await repository.insertSemester(
        const Semester(name: 'Semester 1', orderIndex: 1),
      );
      expect(sem.id, isNotNull);

      final course = await repository.insertCourse(
        Course(semesterId: sem.id!, name: 'Algoritma', credits: 3, grade: 'A'),
      );
      expect(course.id, isNotNull);

      var all = await repository.getAllSemestersWithCourses();
      expect(all.length, 1);
      expect(all.first.courses.length, 1);
      expect(all.first.courses.first.name, 'Algoritma');

      await repository.updateSemester(sem.copyWith(name: 'Semester 1 Ganjil'));
      await repository.updateCourse(course.copyWith(grade: 'B+'));

      all = await repository.getAllSemestersWithCourses();
      expect(all.first.name, 'Semester 1 Ganjil');
      expect(all.first.courses.first.grade, 'B+');

      await repository.deleteCourse(course.id!);
      all = await repository.getAllSemestersWithCourses();
      expect(all.first.courses, isEmpty);
    });

    test(
      'Menghapus semester ikut menghapus seluruh mata kuliahnya (CASCADE)',
      () async {
        final sem = await repository.insertSemester(
          const Semester(name: 'Semester 1', orderIndex: 1),
        );
        await repository.insertCourse(
          Course(
            semesterId: sem.id!,
            name: 'Basis Data',
            credits: 3,
            grade: 'A',
          ),
        );

        await repository.deleteSemester(sem.id!);

        final db = await dbHelper.database;
        final remainingCourses = await db.query(DatabaseHelper.tableCourses);
        expect(remainingCourses, isEmpty);
      },
    );

    test('Transaksi rollback saat salah satu operasi gagal', () async {
      await expectLater(
        repository.transaction((transaction) async {
          await repository.insertSemester(
            const Semester(name: 'Semester Rollback', orderIndex: 1),
            executor: transaction,
          );
          throw Exception('Simulasi kegagalan transaksi');
        }),
        throwsException,
      );

      final all = await repository.getAllSemestersWithCourses();
      expect(all, isEmpty);
    });
  });

  group('InputValidator', () {
    test('Validasi nama semester menolak kosong dan duplikat', () {
      expect(InputValidator.validateSemesterName(''), isNotNull);
      expect(
        InputValidator.validateSemesterName(
          'semester 1',
          existingNames: ['Semester 1'],
        ),
        isNotNull,
      );
      expect(
        InputValidator.validateSemesterName(
          'Semester 1',
          existingNames: ['Semester 1'],
          currentName: 'Semester 1',
        ),
        isNull,
      );
    });

    test('Validasi SKS hanya menerima bilangan bulat 1-6', () {
      expect(InputValidator.validateCreditsText('0'), isNotNull);
      expect(InputValidator.validateCreditsText('7'), isNotNull);
      expect(InputValidator.validateCreditsText('3.5'), isNotNull);
      expect(InputValidator.validateCreditsText('3'), isNull);
    });

    test('Validasi nilai huruf hanya menerima daftar valid', () {
      expect(InputValidator.validateGrade(null), isNotNull);
      expect(InputValidator.validateGrade('A-'), isNotNull);
      expect(InputValidator.validateGrade('B+'), isNull);
    });

    test('Validasi target IPK menerima 0,00-4,00 dan mendukung koma', () {
      expect(InputValidator.validateTargetIpkText(''), isNotNull);
      expect(InputValidator.validateTargetIpkText('-0.1'), isNotNull);
      expect(InputValidator.validateTargetIpkText('4,01'), isNotNull);
      expect(InputValidator.validateTargetIpkText('3,50'), isNull);
      expect(InputValidator.validateTargetIpkText('4.00'), isNull);
    });
  });

  group('StudyProvider', () {
    late DatabaseHelper dbHelper;
    late StudyProvider provider;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      dbHelper = DatabaseHelper.forTesting(
        databaseFactory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      provider = StudyProvider(repository: StudyRepository(dbHelper: dbHelper));
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test(
      'Status awal kosong dan menghitung IPS/IPK/batas SKS setelah CRUD',
      () async {
        await provider.loadSemesters();
        expect(provider.isLoading, isFalse);
        expect(provider.hasError, isFalse);
        expect(provider.isEmpty, isTrue);
        expect(provider.ipk, isNull);
        expect(provider.nextSemesterMaxCredits, isNull);

        final sem1 = await provider.addSemester('Semester 1');
        await provider.addCourse(
          semesterId: sem1.id!,
          name: 'Pemrograman',
          credits: 3,
          grade: 'A',
        );
        await provider.addCourse(
          semesterId: sem1.id!,
          name: 'Matematika',
          credits: 2,
          grade: 'B',
        );
        await provider.addCourse(
          semesterId: sem1.id!,
          name: 'Fisika',
          credits: 3,
          grade: 'C',
        );

        expect(provider.isEmpty, isFalse);
        expect(provider.totalCredits, 8);
        expect(provider.ipk, 3.00);
        expect(provider.latestSemesterIps, 3.00);
        expect(provider.nextSemesterMaxCredits, 24);

        final sim = provider.simulateTarget(
          targetIpk: 3.20,
          nextSemesterCredits: 8,
        );
        expect(sim.status, TargetSimulationStatus.achievable);
      },
    );

    test('Menolak input tidak valid sesuai aturan bisnis', () async {
      await provider.loadSemesters();
      final sem = await provider.addSemester('Semester 1');

      await expectLater(provider.addSemester('  '), throwsArgumentError);
      await expectLater(
        provider.addSemester('semester 1'),
        throwsArgumentError,
      );
      await expectLater(
        provider.addCourse(
          semesterId: sem.id!,
          name: '',
          credits: 3,
          grade: 'A',
        ),
        throwsArgumentError,
      );
      await expectLater(
        provider.addCourse(
          semesterId: sem.id!,
          name: 'Basis Data',
          credits: 7,
          grade: 'A',
        ),
        throwsArgumentError,
      );
      await expectLater(
        provider.addCourse(
          semesterId: sem.id!,
          name: 'Basis Data',
          credits: 3,
          grade: 'Z',
        ),
        throwsArgumentError,
      );
      expect(
        () => provider.simulateTarget(targetIpk: 4.5, nextSemesterCredits: 20),
        throwsArgumentError,
      );
    });

    test('Menyimpan status error saat database gagal dimuat', () async {
      final failingProvider = StudyProvider(repository: _FailingRepository());
      await failingProvider.loadSemesters();

      expect(failingProvider.isLoading, isFalse);
      expect(failingProvider.hasError, isTrue);
      expect(failingProvider.errorMessage, isNotNull);
    });

    test('Sinkronisasi akun langsung menampilkan loading dan membersihkan data lama', () async {
      final delayedRepository = _DelayedRepository(dbHelper: dbHelper);
      final accountProvider = StudyProvider(repository: delayedRepository);

      final syncFuture = accountProvider.syncAccount('uid-akun');

      expect(accountProvider.isLoading, isTrue);
      expect(accountProvider.isEmpty, isTrue);

      delayedRepository.loadGate.complete();
      await syncFuture;

      expect(accountProvider.isLoading, isFalse);
      expect(accountProvider.semesters.single.name, 'Semester Akun');
    });

    test('Retry sinkronisasi ulang switch account setelah gagal', () async {
      final retryRepository = _RetryRepository(dbHelper: dbHelper);
      final accountProvider = StudyProvider(repository: retryRepository);

      await accountProvider.syncAccount('uid-retry');
      expect(accountProvider.hasError, isTrue);

      await accountProvider.retryLoad();

      expect(accountProvider.hasError, isFalse);
      expect(accountProvider.semesters.single.name, 'Semester Setelah Retry');
    });

    test(
      'Target IPK tersimpan dan dipulihkan setelah data dimuat ulang',
      () async {
        await provider.loadSemesters();
        await provider.setTargetIpk(3.75);

        expect(provider.targetIpk, 3.75);

        await provider.loadSemesters();
        expect(provider.targetIpk, 3.75);
      },
    );
  });
}
