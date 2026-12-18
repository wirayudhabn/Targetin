import '../models/semester.dart';
import 'input_validator.dart';

/// Satu baris mata kuliah hasil parsing input cepat multi-baris.
class ParsedCourseLine {
  final String name;
  final int credits;
  final String grade;

  const ParsedCourseLine({
    required this.name,
    required this.credits,
    required this.grade,
  });
}

/// Satu baris data lengkap (beserta nama semester) hasil parsing CSV.
class ParsedCsvCourseLine {
  final String semesterName;
  final String courseName;
  final int credits;
  final String grade;

  const ParsedCsvCourseLine({
    required this.semesterName,
    required this.courseName,
    required this.credits,
    required this.grade,
  });
}

/// Hasil parsing dengan daftar data valid dan daftar pesan kesalahan per baris.
class BulkParseResult<T> {
  final List<T> items;
  final List<String> errors;

  const BulkParseResult({
    required this.items,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
}

/// Layanan Dart murni untuk parsing input cepat multi-baris serta ekspor/impor
/// format CSV (pemisah koma, titik koma, atau tab) tanpa dependensi tambahan.
class BulkImportService {
  BulkImportService._();

  /// Memecah baris teks berdasarkan pemisah yang paling sesuai (tab, `;`, atau `,`).
  static List<String> _splitFields(String line) {
    if (line.contains('\t')) {
      return line.split('\t').map((e) => e.trim()).toList();
    }
    if (line.contains(';')) {
      return line.split(';').map((e) => e.trim()).toList();
    }
    return line.split(',').map((e) => e.trim()).toList();
  }

  /// Parsing teks multi-baris mata kuliah untuk satu semester:
  /// `Nama Mata Kuliah, SKS, Nilai`
  static BulkParseResult<ParsedCourseLine> parseCourseLines(String rawText) {
    final items = <ParsedCourseLine>[];
    final errors = <String>[];
    final lines = rawText.split(RegExp(r'\r?\n'));

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final rowNumber = i + 1;
      final parts = _splitFields(line);
      if (parts.length < 3) {
        errors.add(
          'Baris $rowNumber: format harus "Nama, SKS, Nilai" (contoh: Algoritma, 3, A).',
        );
        continue;
      }

      // Mendukung nama mata kuliah yang kebetulan mengandung koma dengan
      // mengambil 2 kolom terakhir sebagai SKS dan Nilai.
      final gradeRaw = parts[parts.length - 1].toUpperCase();
      final creditsRaw = parts[parts.length - 2];
      final nameRaw = parts.sublist(0, parts.length - 2).join(', ').trim();

      final nameError = InputValidator.validateCourseName(nameRaw);
      if (nameError != null) {
        errors.add('Baris $rowNumber: $nameError');
        continue;
      }
      final creditsError = InputValidator.validateCreditsText(creditsRaw);
      if (creditsError != null) {
        errors.add('Baris $rowNumber: $creditsError');
        continue;
      }
      final gradeError = InputValidator.validateGrade(gradeRaw);
      if (gradeError != null) {
        errors.add('Baris $rowNumber: $gradeError');
        continue;
      }

      items.add(
        ParsedCourseLine(
          name: nameRaw,
          credits: int.parse(creditsRaw),
          grade: gradeRaw,
        ),
      );
    }

    return BulkParseResult(items: items, errors: errors);
  }

  /// Mengekspor seluruh data semester dan mata kuliah menjadi teks CSV standar.
  static String exportToCsv(List<Semester> semesters) {
    final buffer = StringBuffer()..writeln('Semester,Mata Kuliah,SKS,Nilai');
    for (final semester in semesters) {
      if (semester.courses.isEmpty) {
        buffer.writeln('${_escapeCsv(semester.name)},,,');
        continue;
      }
      for (final course in semester.courses) {
        buffer.writeln(
          '${_escapeCsv(semester.name)},${_escapeCsv(course.name)},${course.credits},${course.grade}',
        );
      }
    }
    return buffer.toString().trimRight();
  }

  static String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Parsing teks CSV riwayat studi lengkap:
  /// `Semester, Mata Kuliah, SKS, Nilai` (baris header dilewati otomatis).
  static BulkParseResult<ParsedCsvCourseLine> parseCsv(String rawCsv) {
    final items = <ParsedCsvCourseLine>[];
    final errors = <String>[];
    final lines = rawCsv.split(RegExp(r'\r?\n'));

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final rowNumber = i + 1;
      final parts = _splitFields(line);

      // Lewati baris header jika ada.
      if (i == 0 &&
          parts.length >= 2 &&
          parts[0].toLowerCase() == 'semester') {
        continue;
      }

      if (parts.length < 4) {
        errors.add(
          'Baris $rowNumber: format CSV harus "Semester, Mata Kuliah, SKS, Nilai".',
        );
        continue;
      }

      final semesterName = parts[0].replaceAll('"', '').trim();
      final gradeRaw = parts[parts.length - 1].replaceAll('"', '').trim().toUpperCase();
      final creditsRaw = parts[parts.length - 2].replaceAll('"', '').trim();
      final courseName = parts
          .sublist(1, parts.length - 2)
          .join(', ')
          .replaceAll('"', '')
          .trim();

      if (semesterName.isEmpty) {
        errors.add('Baris $rowNumber: Nama semester tidak boleh kosong.');
        continue;
      }

      // Mendukung baris semester kosong dari hasil ekspor CSV.
      if (courseName.isEmpty && creditsRaw.isEmpty && gradeRaw.isEmpty) {
        items.add(
          ParsedCsvCourseLine(
            semesterName: semesterName,
            courseName: '',
            credits: 0,
            grade: '',
          ),
        );
        continue;
      }

      final nameError = InputValidator.validateCourseName(courseName);
      if (nameError != null) {
        errors.add('Baris $rowNumber: $nameError');
        continue;
      }
      final creditsError = InputValidator.validateCreditsText(creditsRaw);
      if (creditsError != null) {
        errors.add('Baris $rowNumber: $creditsError');
        continue;
      }
      final gradeError = InputValidator.validateGrade(gradeRaw);
      if (gradeError != null) {
        errors.add('Baris $rowNumber: $gradeError');
        continue;
      }

      items.add(
        ParsedCsvCourseLine(
          semesterName: semesterName,
          courseName: courseName,
          credits: int.parse(creditsRaw),
          grade: gradeRaw,
        ),
      );
    }

    return BulkParseResult(items: items, errors: errors);
  }
}
