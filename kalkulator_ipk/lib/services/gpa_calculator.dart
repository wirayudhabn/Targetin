import '../models/course.dart';
import '../models/semester.dart';
import 'grading_rules.dart';

/// Status hasil simulasi target IPK semester berikutnya.
enum TargetSimulationStatus {
  /// Target dapat dicapai dalam satu semester (IPS minimal <= 4,00).
  achievable,

  /// Target sudah tercapai atau terlampaui (IPS minimal <= 0,00).
  alreadyAchieved,

  /// Target tidak mungkin dicapai dalam satu semester (IPS minimal > 4,00).
  impossible,
}

/// Hasil terstruktur dari simulasi target IPK.
class TargetSimulationResult {
  final TargetSimulationStatus status;

  /// IPS minimal yang dibutuhkan (dibulatkan ke atas 2 desimal),
  /// bernilai null jika status alreadyAchieved atau impossible.
  final double? requiredIps;

  const TargetSimulationResult({
    required this.status,
    this.requiredIps,
  });
}

/// Kumpulan fungsi perhitungan IPS, IPK, batas SKS, dan simulasi target.
///
/// Seluruh perhitungan menggunakan aritmetika integer (skala puluhan/ratusan)
/// untuk mencegah kesalahan representasi floating-point, dan membaca seluruh
/// angka aturan dari [GradingRules].
class GpaCalculator {
  GpaCalculator._();

  /// Menghitung total SKS dari daftar mata kuliah.
  static int calculateTotalCredits(List<Course> courses) {
    var totalCredits = 0;
    for (final course in courses) {
      totalCredits += course.credits;
    }
    return totalCredits;
  }

  /// Menghitung IPS untuk satu daftar mata kuliah, dibulatkan 2 desimal (round half up).
  /// Mengembalikan null jika total SKS = 0 untuk menghindari pembagian dengan nol.
  static double? calculateIps(List<Course> courses) {
    final totalCredits = calculateTotalCredits(courses);
    if (totalCredits <= 0) {
      return null;
    }

    var totalWeightedTenths = 0;
    for (final course in courses) {
      final weightInTenths = GradingRules.gradeWeightsInTenths[course.grade];
      if (weightInTenths == null) {
        throw ArgumentError('Nilai huruf tidak dikenal: ${course.grade}');
      }
      totalWeightedTenths += course.credits * weightInTenths;
    }

    // Konversi dari skala puluhan (gradeScaleFactor = 10) ke skala ratusan
    // (scaleFactor = 100) dengan mengalikan faktor perbandingan (100 / 10 = 10).
    const factorToHundredths =
        GradingRules.scaleFactor ~/ GradingRules.gradeScaleFactor;
    final numerator = totalWeightedTenths * factorToHundredths;
    final ipsInHundredths = _divideRoundHalfUp(numerator, totalCredits);

    return ipsInHundredths / GradingRules.scaleFactor;
  }

  /// Menghitung IPK kumulatif dari seluruh mata kuliah di semua semester
  /// (bukan rata-rata IPS tiap semester). Mengembalikan null jika total SKS = 0.
  static double? calculateIpk(List<Semester> semesters) {
    final allCourses = <Course>[];
    for (final semester in semesters) {
      allCourses.addAll(semester.courses);
    }
    return calculateIps(allCourses);
  }

  /// Menghitung total SKS kumulatif dari seluruh semester.
  static int calculateCumulativeCredits(List<Semester> semesters) {
    var total = 0;
    for (final semester in semesters) {
      total += calculateTotalCredits(semester.courses);
    }
    return total;
  }

  /// Menentukan batas SKS semester berikutnya berdasarkan IPS yang sudah
  /// dibulatkan 2 desimal.
  static int getMaxCredits(double ips) {
    final ipsInHundredths = _doubleToHundredthsRoundHalfUp(ips);
    for (final rule in GradingRules.creditLimitRules) {
      if (ipsInHundredths >= rule.minIpsInHundredths) {
        return rule.maxCredits;
      }
    }
    return GradingRules.defaultMinCredits;
  }

  /// Mensimulasikan IPS minimal yang dibutuhkan pada semester depan agar IPK
  /// mencapai [targetIpk]. Hasil dibulatkan ke atas (ceil) pada 2 desimal agar
  /// IPS yang disarankan benar-benar cukup untuk mencapai target.
  static TargetSimulationResult simulateTargetIps({
    required double currentIpk,
    required int completedCredits,
    required double targetIpk,
    required int nextSemesterCredits,
  }) {
    if (completedCredits < 0) {
      throw ArgumentError('SKS yang sudah ditempuh tidak boleh negatif.');
    }
    if (nextSemesterCredits <= 0) {
      throw ArgumentError('SKS semester depan harus lebih dari 0.');
    }

    final currentIpkInHundredths = _doubleToHundredthsRoundHalfUp(currentIpk);
    final targetIpkInHundredths = _doubleToHundredthsRoundHalfUp(targetIpk);

    // Rumus: (target * (SKS_lama + SKS_baru) - IPK_lama * SKS_lama) / SKS_baru
    final numerator =
        targetIpkInHundredths * (completedCredits + nextSemesterCredits) -
            currentIpkInHundredths * completedCredits;

    if (numerator <= 0) {
      return const TargetSimulationResult(
        status: TargetSimulationStatus.alreadyAchieved,
      );
    }

    // Pembulatan ke atas (ceil) dalam skala ratusan: (a + b - 1) ~/ b
    final requiredInHundredths =
        (numerator + nextSemesterCredits - 1) ~/ nextSemesterCredits;

    if (requiredInHundredths > GradingRules.maxIpsInHundredths) {
      return const TargetSimulationResult(
        status: TargetSimulationStatus.impossible,
      );
    }

    return TargetSimulationResult(
      status: TargetSimulationStatus.achievable,
      requiredIps: requiredInHundredths / GradingRules.scaleFactor,
    );
  }

  /// Membagi [numerator] dengan [denominator] (keduanya non-negatif)
  /// menggunakan pembulatan round half up secara eksplisit.
  static int _divideRoundHalfUp(int numerator, int denominator) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    // Jika sisa >= setengah pembagi, bulatkan ke atas.
    if (remainder * 2 >= denominator) {
      return quotient + 1;
    }
    return quotient;
  }

  /// Mengonversi nilai desimal ke integer skala ratusan dengan round half up.
  static int _doubleToHundredthsRoundHalfUp(double value) {
    // Tambahkan epsilon kecil sebelum .round() tidak selalu aman untuk angka negatif,
    // sehingga kita gunakan pendekatan integer eksplisit untuk nilai non-negatif.
    if (value <= 0) {
      return (value * GradingRules.scaleFactor).round();
    }
    final scaled = value * GradingRules.scaleFactor;
    final floorVal = scaled.floor();
    final fraction = scaled - floorVal;
    // Gunakan toleransi 1e-9 untuk mengompensasi representasi biner double (mis. 2.99 * 100 = 298.99999999999994).
    if (fraction >= 0.5 - 1e-9) {
      return floorVal + 1;
    }
    return floorVal;
  }
}
