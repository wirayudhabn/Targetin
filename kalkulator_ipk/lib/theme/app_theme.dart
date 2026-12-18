import 'package:material_ui/material_ui.dart';

/// Gaya warna untuk chip nilai huruf agar mudah dipindai pada mode terang dan gelap.
class GradeChipColors {
  final Color background;
  final Color foreground;

  const GradeChipColors({
    required this.background,
    required this.foreground,
  });
}

/// Konfigurasi tema Material 3 untuk mode terang dan mode gelap
/// sesuai panduan di `docs/design-system.md`.
class AppTheme {
  AppTheme._();

  // Token warna utama (Education Teal + Amber Accent)
  // #0F766E dipakai untuk primary agar teks putih di atasnya mencapai rasio kontras 5,47:1 (>= 4,5:1).
  // #0D9488 dipertahankan khusus untuk elemen besar (garis grafik, ikon besar, judul tebal).
  static const Color _lightPrimary = Color(0xFF0F766E);
  static const Color _lightSecondary = Color(0xFF115E59);
  static const Color brandTealLarge = Color(0xFF0D9488);
  static const Color _lightTertiary = Color(0xFFD97706);
  static const Color _lightSurface = Color(0xFFF4FBF9);
  static const Color _lightCard = Color(0xFFFFFFFF);
  static const Color _lightSurfaceHigh = Color(0xFFE6F4F1);
  static const Color _lightOnSurface = Color(0xFF0F172A);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);
  static const Color _lightOutlineVariant = Color(0xFFCBD5E1);
  static const Color _lightError = Color(0xFFDC2626);

  static const Color _darkPrimary = Color(0xFF2DD4BF);
  static const Color _darkOnPrimary = Color(0xFF042F2E);
  static const Color _darkSecondary = Color(0xFF5EEAD4);
  static const Color _darkTertiary = Color(0xFFFBBF24);
  static const Color _darkSurface = Color(0xFF0B1314);
  static const Color _darkCard = Color(0xFF121E20);
  static const Color _darkSurfaceHigh = Color(0xFF1A2B2E);
  static const Color _darkOnSurface = Color(0xFFF1F5F9);
  static const Color _darkOnSurfaceVariant = Color(0xFF94A3B8);
  static const Color _darkOutlineVariant = Color(0xFF283E42);
  static const Color _darkError = Color(0xFFF87171);

  static const double cardRadius = 16;
  static const double chipRadius = 10;

  /// Mengembalikan durasi animasi standar (200-300 ms) dan menghormati pengaturan
  /// "kurangi animasi" dari sistem agar tetap nyaman bagi pengguna sensitif gerak.
  static Duration motionDuration(BuildContext context, {int milliseconds = 250}) {
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return disableAnimations ? Duration.zero : Duration(milliseconds: milliseconds);
  }

  /// Mengembalikan pasangan warna latar & teks untuk chip nilai huruf.
  static GradeChipColors gradeChipColors(String grade, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (grade) {
      case 'A':
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF14532D),
                foreground: Color(0xFF86EFAC),
              )
            : const GradeChipColors(
                background: Color(0xFFDCFCE7),
                foreground: Color(0xFF166534),
              );
      case 'B+':
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF134E4A),
                foreground: Color(0xFF5EEAD4),
              )
            : const GradeChipColors(
                background: Color(0xFFCCFBF1),
                foreground: Color(0xFF115E59),
              );
      case 'B':
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF1E3A8A),
                foreground: Color(0xFF93C5FD),
              )
            : const GradeChipColors(
                background: Color(0xFFDBEAFE),
                foreground: Color(0xFF1E40AF),
              );
      case 'C+':
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF78350F),
                foreground: Color(0xFFFCD34D),
              )
            : const GradeChipColors(
                background: Color(0xFFFEF3C7),
                foreground: Color(0xFF92400E),
              );
      case 'C':
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF7C2D12),
                foreground: Color(0xFFFDBA74),
              )
            : const GradeChipColors(
                background: Color(0xFFFFEDD5),
                foreground: Color(0xFF9A3412),
              );
      case 'D':
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF831843),
                foreground: Color(0xFFF9A8D4),
              )
            : const GradeChipColors(
                background: Color(0xFFFCE7F3),
                foreground: Color(0xFF9D174D),
              );
      case 'E':
      default:
        return isDark
            ? const GradeChipColors(
                background: Color(0xFF7F1D1D),
                foreground: Color(0xFFFCA5A5),
              )
            : const GradeChipColors(
                background: Color(0xFFFEE2E2),
                foreground: Color(0xFF991B1B),
              );
    }
  }

  /// Gradasi untuk kartu hero IPK pada Dashboard (kontras putih >= 5,47:1).
  static LinearGradient heroCardGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF115E59), Color(0xFF0F3D3E)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [_lightPrimary, _lightSecondary],
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFCCFBF1),
      onPrimaryContainer: Color(0xFF115E59),
      secondary: _lightSecondary,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE6F4F1),
      onSecondaryContainer: _lightOnSurface,
      tertiary: _lightTertiary,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFFEF3C7),
      onTertiaryContainer: Color(0xFF78350F),
      error: _lightError,
      onError: Colors.white,
      surface: _lightSurface,
      onSurface: _lightOnSurface,
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: _lightOutlineVariant,
      outlineVariant: _lightOutlineVariant,
      surfaceContainerLow: _lightCard,
      surfaceContainerHigh: _lightSurfaceHigh,
    );
    return _buildTheme(colorScheme);
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: _darkOnPrimary,
      primaryContainer: Color(0xFF115E59),
      onPrimaryContainer: Color(0xFFCCFBF1),
      secondary: _darkSecondary,
      onSecondary: _darkOnPrimary,
      secondaryContainer: _darkSurfaceHigh,
      onSecondaryContainer: _darkOnSurface,
      tertiary: _darkTertiary,
      onTertiary: Color(0xFF451A03),
      tertiaryContainer: Color(0xFF78350F),
      onTertiaryContainer: Color(0xFFFEF3C7),
      error: _darkError,
      onError: Color(0xFF450A0A),
      surface: _darkSurface,
      onSurface: _darkOnSurface,
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: _darkOutlineVariant,
      outlineVariant: _darkOutlineVariant,
      surfaceContainerLow: _darkCard,
      surfaceContainerHigh: _darkSurfaceHigh,
    );
    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: isDark ? const Color(0xFF1E293B) : _lightOnSurface,
        contentTextStyle: const TextStyle(color: Colors.white),
      ),
      textTheme: const TextTheme(
        displayMedium: TextStyle(
          fontSize: 42,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.0,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
