/// Helper pemformatan angka akademik agar konsisten dengan format Indonesia (koma).
String formatGpa(double? value) {
  if (value == null) return '-';
  return value.toStringAsFixed(2).replaceAll('.', ',');
}

/// Memformat selisih tren IPS, misal `+0,15` atau `-0,08`.
String formatTrend(double value) {
  final sign = value > 0 ? '+' : '';
  return '$sign${value.toStringAsFixed(2).replaceAll('.', ',')}';
}
