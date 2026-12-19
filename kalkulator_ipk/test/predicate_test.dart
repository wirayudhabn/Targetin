import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/services/grading_rules.dart';

void main() {
  group('GradingRules.getPredicate (FR-15)', () {
    test('Mengembalikan null jika IPK belum tersedia', () {
      expect(GradingRules.getPredicate(null), isNull);
    });

    test('Mengembalikan predikat yang sesuai untuk tiap rentang IPK', () {
      expect(GradingRules.getPredicate(3.85), 'Cumlaude');
      expect(GradingRules.getPredicate(3.51), 'Cumlaude');
      expect(GradingRules.getPredicate(3.50), 'Sangat Memuaskan');
      expect(GradingRules.getPredicate(3.01), 'Sangat Memuaskan');
      expect(GradingRules.getPredicate(3.00), 'Memuaskan');
      expect(GradingRules.getPredicate(2.76), 'Memuaskan');
      expect(GradingRules.getPredicate(2.75), 'Cukup');
      expect(GradingRules.getPredicate(2.00), 'Cukup');
      expect(GradingRules.getPredicate(1.99), 'Perlu Peningkatan');
    });
  });
}
