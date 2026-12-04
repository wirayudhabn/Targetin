import 'grading_rules.dart';

/// Kumpulan fungsi validasi input form dan operasi data.
///
/// Mengembalikan `null` jika valid, atau pesan error berbahasa Indonesia
/// yang jelas jika input tidak memenuhi aturan bisnis.
class InputValidator {
  InputValidator._();

  /// Validasi nama semester: tidak kosong dan tidak duplikat.
  static String? validateSemesterName(
    String? value, {
    Iterable<String> existingNames = const [],
    String? currentName,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama semester tidak boleh kosong.';
    }

    final normalized = trimmed.toLowerCase();
    final normalizedCurrent = currentName?.trim().toLowerCase();

    for (final existing in existingNames) {
      final normalizedExisting = existing.trim().toLowerCase();
      if (normalizedCurrent != null &&
          normalizedExisting == normalizedCurrent) {
        continue;
      }
      if (normalizedExisting == normalized) {
        return 'Nama semester sudah ada, gunakan nama lain.';
      }
    }

    return null;
  }

  /// Validasi nama mata kuliah: tidak boleh kosong.
  static String? validateCourseName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama mata kuliah tidak boleh kosong.';
    }
    return null;
  }

  /// Validasi input teks SKS: harus bilangan bulat antara 1 sampai 6.
  static String? validateCreditsText(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'SKS tidak boleh kosong.';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'SKS harus berupa bilangan bulat.';
    }
    return validateCredits(parsed);
  }

  /// Validasi nilai integer SKS: antara [GradingRules.minCreditsPerCourse]
  /// sampai [GradingRules.maxCreditsPerCourse].
  static String? validateCredits(int? credits) {
    if (credits == null ||
        credits < GradingRules.minCreditsPerCourse ||
        credits > GradingRules.maxCreditsPerCourse) {
      return 'SKS harus bilangan bulat antara '
          '${GradingRules.minCreditsPerCourse} sampai '
          '${GradingRules.maxCreditsPerCourse}.';
    }
    return null;
  }

  /// Validasi nilai huruf: wajib dipilih dari daftar [GradingRules.validGrades].
  static String? validateGrade(String? value) {
    if (value == null || !GradingRules.validGrades.contains(value)) {
      return 'Nilai huruf wajib dipilih dari daftar yang tersedia.';
    }
    return null;
  }

  /// Mengurai teks angka desimal (mendukung koma `,` maupun titik `.`).
  static double? parseDecimal(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed.replaceAll(',', '.'));
  }

  /// Validasi input teks target IPK: harus antara 0,00 sampai 4,00.
  static String? validateTargetIpkText(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Target IPK tidak boleh kosong.';
    }
    final parsed = parseDecimal(trimmed);
    if (parsed == null) {
      return 'Target IPK harus berupa angka yang valid.';
    }
    return validateTargetIpk(parsed);
  }

  /// Validasi nilai desimal target IPK: antara 0,00 sampai [GradingRules.maxIps].
  static String? validateTargetIpk(double? targetIpk) {
    if (targetIpk == null ||
        targetIpk.isNaN ||
        targetIpk < 0 ||
        targetIpk > GradingRules.maxIps) {
      return 'Target IPK harus antara 0,00 sampai '
          '${GradingRules.maxIps.toStringAsFixed(2).replaceAll('.', ',')}.';
    }
    return null;
  }
}
