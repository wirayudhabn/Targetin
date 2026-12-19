import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/models/course.dart';
import 'package:kalkulator_ipk/models/semester.dart';
import 'package:kalkulator_ipk/services/bulk_import_service.dart';

void main() {
  group('BulkImportService', () {
    test('parseCourseLines mendukung koma, titik koma, dan tab', () {
      const input = '''
Algoritma, 3, A
Basis Data; 3; b+
Kalkulus\t4\tB
''';
      final result = BulkImportService.parseCourseLines(input);
      expect(result.hasErrors, isFalse);
      expect(result.items.length, 3);
      expect(result.items[0].name, 'Algoritma');
      expect(result.items[0].credits, 3);
      expect(result.items[0].grade, 'A');
      expect(result.items[1].grade, 'B+');
      expect(result.items[2].credits, 4);
    });

    test(
      'parseCourseLines melaporkan error untuk format atau nilai tidak valid',
      () {
        const input = '''
Baris salah format
Matematika, 9, A
Fisika, 3, Z
''';
        final result = BulkImportService.parseCourseLines(input);
        expect(result.items, isEmpty);
        expect(result.errors.length, 3);
      },
    );

    test('exportToCsv dan parseCsv dapat melakukan round-trip data', () {
      final semesters = [
        Semester(
          id: 1,
          name: 'Semester 1',
          orderIndex: 0,
          courses: const [
            Course(
              id: 1,
              semesterId: 1,
              name: 'Algoritma',
              credits: 3,
              grade: 'A',
            ),
            Course(
              id: 2,
              semesterId: 1,
              name: 'Basis Data',
              credits: 3,
              grade: 'B+',
            ),
          ],
        ),
        const Semester(id: 2, name: 'Semester 2', orderIndex: 1, courses: []),
      ];

      final csv = BulkImportService.exportToCsv(semesters);
      final parsed = BulkImportService.parseCsv(csv);

      expect(parsed.hasErrors, isFalse);
      expect(parsed.items.length, 3);
      expect(parsed.items[0].semesterName, 'Semester 1');
      expect(parsed.items[0].courseName, 'Algoritma');
      expect(parsed.items[2].semesterName, 'Semester 2');
      expect(parsed.items[2].courseName, isEmpty);
    });

    test('parseCsv mempertahankan koma, kutip, dan baris baru dalam nama', () {
      const csv =
          'Semester,Mata Kuliah,SKS,Nilai\n'
          '"Semester, Khusus","Algoritma ""Lanjut""\n'
          'Praktikum",3,A';

      final parsed = BulkImportService.parseCsv(csv);

      expect(parsed.hasErrors, isFalse);
      expect(parsed.items.single.semesterName, 'Semester, Khusus');
      expect(parsed.items.single.courseName, 'Algoritma "Lanjut"\nPraktikum');
    });

    test('parseCsv melewati baris kosong dan mendukung titik koma', () {
      const csv =
          '\n\nSemester;Mata Kuliah;SKS;Nilai\n'
          'Semester 1;Algoritma;3;A';

      final parsed = BulkImportService.parseCsv(csv);

      expect(parsed.hasErrors, isFalse);
      expect(parsed.items.single.semesterName, 'Semester 1');
      expect(parsed.items.single.courseName, 'Algoritma');
    });
  });
}
