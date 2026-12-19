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

  const BulkParseResult({required this.items, required this.errors});

  bool get hasErrors => errors.isNotEmpty;
}

/// Layanan Dart murni untuk parsing input cepat multi-baris serta ekspor/impor
/// format CSV (pemisah koma, titik koma, atau tab) tanpa dependensi tambahan.
class BulkImportService {
  BulkImportService._();

  /// Memecah baris teks berdasarkan pemisah yang paling sesuai (tab, `;`, atau `,`).
  static List<String> _splitFields(String line) {
    final delimiter = _detectDelimiter(line);
    return _parseDelimitedRows(line, delimiter).first;
  }

  static String _detectDelimiter(String raw) {
    final sample = raw.trimLeft();
    var tabCount = 0;
    var semicolonCount = 0;
    var commaCount = 0;
    var inQuotes = false;

    for (var i = 0; i < sample.length; i++) {
      final char = sample[i];
      if (char == '"') {
        if (inQuotes && i + 1 < sample.length && sample[i + 1] == '"') {
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (!inQuotes) {
        if (char == '\t') {
          tabCount++;
        } else if (char == ';') {
          semicolonCount++;
        } else if (char == ',') {
          commaCount++;
        } else if (char == '\n' || char == '\r') {
          break;
        }
      }
    }

    if (tabCount >= semicolonCount && tabCount >= commaCount && tabCount > 0) {
      return '\t';
    }
    if (semicolonCount >= commaCount && semicolonCount > 0) {
      return ';';
    }
    return ',';
  }

  static List<List<String>> _parseDelimitedRows(String raw, String delimiter) {
    final rows = <List<String>>[];
    var fields = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    void addField() {
      fields.add(field.toString().trim());
      field.clear();
    }

    void addRow() {
      addField();
      rows.add(fields);
      fields = <String>[];
    }

    for (var i = 0; i < raw.length; i++) {
      final char = raw[i];
      if (char == '"') {
        if (inQuotes && i + 1 < raw.length && raw[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (!inQuotes && char == delimiter) {
        addField();
      } else if (!inQuotes && (char == '\n' || char == '\r')) {
        if (char == '\r' && i + 1 < raw.length && raw[i + 1] == '\n') {
          i++;
        }
        addRow();
      } else {
        field.write(char);
      }
    }

    if (field.isNotEmpty || fields.isNotEmpty) {
      addRow();
    }
    return rows;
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
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  /// Parsing teks CSV riwayat studi lengkap:
  /// `Semester, Mata Kuliah, SKS, Nilai` (baris header dilewati otomatis).
  static BulkParseResult<ParsedCsvCourseLine> parseCsv(String rawCsv) {
    final items = <ParsedCsvCourseLine>[];
    final errors = <String>[];
    final delimiter = _detectDelimiter(rawCsv);
    final rows = _parseDelimitedRows(rawCsv, delimiter);

    var hasSeenDataRow = false;
    for (var i = 0; i < rows.length; i++) {
      final parts = rows[i];
      if (parts.every((field) => field.isEmpty)) continue;

      final rowNumber = i + 1;

      // Lewati baris header jika ada.
      if (!hasSeenDataRow &&
          parts.length >= 2 &&
          parts[0].toLowerCase() == 'semester') {
        hasSeenDataRow = true;
        continue;
      }
      hasSeenDataRow = true;

      if (parts.length < 4) {
        errors.add(
          'Baris $rowNumber: format CSV harus "Semester, Mata Kuliah, SKS, Nilai".',
        );
        continue;
      }

      final semesterName = parts[0].trim();
      final gradeRaw = parts[parts.length - 1].trim().toUpperCase();
      final creditsRaw = parts[parts.length - 2].trim();
      final courseName = parts.sublist(1, parts.length - 2).join(', ').trim();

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
