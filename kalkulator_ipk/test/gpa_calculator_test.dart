import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/models/course.dart';
import 'package:kalkulator_ipk/models/semester.dart';
import 'package:kalkulator_ipk/services/gpa_calculator.dart';

void main() {
  group('GpaCalculator - Contoh Uji Wajib Dosen', () {
    test('Contoh 1: A (3 SKS), B (2 SKS), C (3 SKS) -> IPS 3,00, batas SKS 24',
        () {
      final courses = [
        const Course(semesterId: 1, name: 'MK 1', credits: 3, grade: 'A'),
        const Course(semesterId: 1, name: 'MK 2', credits: 2, grade: 'B'),
        const Course(semesterId: 1, name: 'MK 3', credits: 3, grade: 'C'),
      ];

      final ips = GpaCalculator.calculateIps(courses);
      expect(ips, 3.00);
      expect(GpaCalculator.getMaxCredits(ips!), 24);
    });

    test('Contoh 2: IPS 2,49 -> batas SKS 18', () {
      expect(GpaCalculator.getMaxCredits(2.49), 18);
    });

    test(
        'Contoh 3: IPK 3,00 (60 SKS), target 3,20, 20 SKS -> IPS minimal 3,80',
        () {
      final result = GpaCalculator.simulateTargetIps(
        currentIpk: 3.00,
        completedCredits: 60,
        targetIpk: 3.20,
        nextSemesterCredits: 20,
      );

      expect(result.status, TargetSimulationStatus.achievable);
      expect(result.requiredIps, 3.80);
    });
  });

  group('GpaCalculator - Kasus Tepi Batas SKS', () {
    test('Batas tepat 3,00 -> 24 SKS', () {
      expect(GpaCalculator.getMaxCredits(3.00), 24);
    });

    test('Batas tepat 2,50 -> 21 SKS', () {
      expect(GpaCalculator.getMaxCredits(2.50), 21);
    });

    test('Batas tepat 2,00 -> 18 SKS', () {
      expect(GpaCalculator.getMaxCredits(2.00), 18);
    });

    test('IPS 2,99 -> 21 SKS', () {
      expect(GpaCalculator.getMaxCredits(2.99), 21);
    });

    test('IPS 1,99 -> 15 SKS', () {
      expect(GpaCalculator.getMaxCredits(1.99), 15);
    });
  });

  group('GpaCalculator - Kasus Tepi IPS, IPK, dan Pembulatan', () {
    test('Semester kosong (0 SKS) mengembalikan null dan tidak bagi nol', () {
      expect(GpaCalculator.calculateIps(const []), isNull);
      expect(
        GpaCalculator.calculateIpk(const [
          Semester(id: 1, name: 'Semester 1', orderIndex: 1),
        ]),
        isNull,
      );
    });

    test('Semua nilai E menghasilkan IPS 0,00 dan batas SKS 15', () {
      final courses = [
        const Course(semesterId: 1, name: 'MK 1', credits: 3, grade: 'E'),
        const Course(semesterId: 1, name: 'MK 2', credits: 2, grade: 'E'),
      ];

      final ips = GpaCalculator.calculateIps(courses);
      expect(ips, 0.00);
      expect(GpaCalculator.getMaxCredits(ips!), 15);
    });

    test('Pembulatan 2 desimal round half up pada x,xx5 (3,375 -> 3,38)', () {
      // (3 * 3,5 + 1 * 3,0) / 4 = 13,5 / 4 = 3,375 -> dibulatkan menjadi 3,38
      final courses = [
        const Course(semesterId: 1, name: 'MK 1', credits: 3, grade: 'B+'),
        const Course(semesterId: 1, name: 'MK 2', credits: 1, grade: 'B'),
      ];

      expect(GpaCalculator.calculateIps(courses), 3.38);
    });

    test('IPK lintas beberapa semester dihitung dari total semua mata kuliah',
        () {
      // Sem 1: A (4 SKS) -> IPS 4,00
      // Sem 2: C+ (2 SKS), D (2 SKS) -> (5,0 + 2,0) / 4 = 1,75
      // Rata-rata IPS = (4,00 + 1,75) / 2 = 2,875 (salah)
      // IPK sebenarnya = (16,0 + 5,0 + 2,0) / 8 = 23,0 / 8 = 2,875 -> 2,88
      // Uji beda SKS: Sem 1: A (6 SKS), Sem 2: C (2 SKS) ->
      // Rata-rata IPS = (4,00 + 2,00)/2 = 3,00; IPK benar = (24 + 4)/8 = 3,50
      final semesters = [
        const Semester(
          id: 1,
          name: 'Semester 1',
          orderIndex: 1,
          courses: [
            Course(semesterId: 1, name: 'Algoritma', credits: 6, grade: 'A'),
          ],
        ),
        const Semester(
          id: 2,
          name: 'Semester 2',
          orderIndex: 2,
          courses: [
            Course(semesterId: 2, name: 'Basis Data', credits: 2, grade: 'C'),
          ],
        ),
      ];

      expect(GpaCalculator.calculateIpk(semesters), 3.50);
      expect(GpaCalculator.calculateCumulativeCredits(semesters), 8);
    });
  });

  group('GpaCalculator - Simulasi Target IPK', () {
    test('Target membutuhkan IPS > 4,00 -> status impossible', () {
      final result = GpaCalculator.simulateTargetIps(
        currentIpk: 2.50,
        completedCredits: 60,
        targetIpk: 3.50,
        nextSemesterCredits: 20,
      );

      expect(result.status, TargetSimulationStatus.impossible);
      expect(result.requiredIps, isNull);
    });

    test('Target sudah tercapai (IPS minimal <= 0) -> status alreadyAchieved',
        () {
      final result = GpaCalculator.simulateTargetIps(
        currentIpk: 3.60,
        completedCredits: 80,
        targetIpk: 2.50,
        nextSemesterCredits: 20,
      );

      expect(result.status, TargetSimulationStatus.alreadyAchieved);
      expect(result.requiredIps, isNull);
    });

    test('Hasil simulasi dibulatkan ke atas (ceil) pada 2 desimal', () {
      // (3,20 * 81 - 3,00 * 60) / 21 = (259,20 - 180,00) / 21 = 79,20 / 21 = 3,7714... -> 3,78
      final result = GpaCalculator.simulateTargetIps(
        currentIpk: 3.00,
        completedCredits: 60,
        targetIpk: 3.20,
        nextSemesterCredits: 21,
      );

      expect(result.status, TargetSimulationStatus.achievable);
      expect(result.requiredIps, 3.78);
    });
  });

  group('Model toMap dan fromMap', () {
    test('Course dan Semester melakukan serialisasi Map dengan benar', () {
      const course = Course(
        id: 10,
        semesterId: 2,
        name: 'Pemrograman Mobile',
        credits: 3,
        grade: 'A',
      );
      final mappedCourse = Course.fromMap(course.toMap());
      expect(mappedCourse.id, 10);
      expect(mappedCourse.semesterId, 2);
      expect(mappedCourse.name, 'Pemrograman Mobile');
      expect(mappedCourse.credits, 3);
      expect(mappedCourse.grade, 'A');

      const semester = Semester(id: 2, name: 'Semester 2', orderIndex: 2);
      final mappedSemester =
          Semester.fromMap(semester.toMap(), courses: [mappedCourse]);
      expect(mappedSemester.id, 2);
      expect(mappedSemester.name, 'Semester 2');
      expect(mappedSemester.orderIndex, 2);
      expect(mappedSemester.courses.length, 1);
    });
  });
}
