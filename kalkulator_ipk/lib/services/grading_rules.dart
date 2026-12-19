/// Aturan bisnis terpusat untuk perhitungan IPS, IPK, dan batas SKS.
///
/// Seluruh angka aturan disimpan di satu file ini agar mudah diubah
/// saat demo tanpa menyentuh logika perhitungan di file lain.
class CreditLimitRule {
  /// Ambang batas bawah IPS dalam skala ratusan (misal 300 = 3,00).
  final int minIpsInHundredths;

  /// Maksimum SKS yang boleh diambil jika memenuhi ambang batas.
  final int maxCredits;

  const CreditLimitRule({
    required this.minIpsInHundredths,
    required this.maxCredits,
  });
}

class GradingRules {
  GradingRules._();

  /// Jumlah angka di belakang koma untuk pembulatan IPS dan IPK.
  static const int decimalPlaces = 2;

  /// Faktor skala untuk menghindari galat floating-point (10^2 = 100).
  static const int scaleFactor = 100;

  /// Faktor skala untuk bobot nilai huruf dalam puluhan (misal A = 40 -> 4,0).
  static const int gradeScaleFactor = 10;

  /// Nilai IPS maksimum dalam skala ratusan (400 = 4,00).
  static const int maxIpsInHundredths = 400;

  /// Nilai IPS maksimum dalam bentuk desimal.
  static const double maxIps = maxIpsInHundredths / scaleFactor;

  /// Batas SKS per mata kuliah untuk validasi input.
  static const int minCreditsPerCourse = 1;
  static const int maxCreditsPerCourse = 6;

  /// Peta bobot nilai huruf dalam skala puluhan agar perhitungan tetap integer.
  static const Map<String, int> gradeWeightsInTenths = {
    'A': 40,
    'B+': 35,
    'B': 30,
    'C+': 25,
    'C': 20,
    'D': 10,
    'E': 0,
  };

  /// Daftar nilai huruf yang valid sesuai urutan dari tertinggi ke terendah.
  static List<String> get validGrades => gradeWeightsInTenths.keys.toList();

  /// Mengambil bobot desimal dari nilai huruf (misal 'B+' -> 3.5).
  static double? getGradeWeight(String grade) {
    final weightInTenths = gradeWeightsInTenths[grade];
    if (weightInTenths == null) return null;
    return weightInTenths / gradeScaleFactor;
  }

  /// Tabel aturan batas SKS diurutkan dari ambang IPS tertinggi ke terendah.
  static const List<CreditLimitRule> creditLimitRules = [
    CreditLimitRule(minIpsInHundredths: 300, maxCredits: 24),
    CreditLimitRule(minIpsInHundredths: 250, maxCredits: 21),
    CreditLimitRule(minIpsInHundredths: 200, maxCredits: 18),
  ];

  /// Batas SKS bawaan jika IPS di bawah semua ambang batas (< 2,00).
  static const int defaultMinCredits = 15;

  /// Tabel predikat kelulusan diurutkan dari ambang IPK tertinggi ke terendah (FR-15).
  static const List<GraduationPredicateRule> predicateRules = [
    GraduationPredicateRule(minIpkInHundredths: 351, label: 'Cumlaude'),
    GraduationPredicateRule(minIpkInHundredths: 301, label: 'Sangat Memuaskan'),
    GraduationPredicateRule(minIpkInHundredths: 276, label: 'Memuaskan'),
    GraduationPredicateRule(minIpkInHundredths: 200, label: 'Cukup'),
  ];

  /// Mengembalikan label predikat berdasarkan IPK yang sudah dibulatkan 2 desimal.
  static String? getPredicate(double? ipk) {
    if (ipk == null) return null;
    final ipkInHundredths = (ipk * scaleFactor).round();
    for (final rule in predicateRules) {
      if (ipkInHundredths >= rule.minIpkInHundredths) {
        return rule.label;
      }
    }
    return 'Perlu Peningkatan';
  }
}

/// Satu aturan ambang predikat kelulusan berdasarkan IPK (skala ratusan).
class GraduationPredicateRule {
  final int minIpkInHundredths;
  final String label;

  const GraduationPredicateRule({
    required this.minIpkInHundredths,
    required this.label,
  });
}
