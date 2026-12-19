import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola pilihan tema aplikasi (terang, gelap, atau ikuti sistem)
/// dan menyimpannya ke perangkat menggunakan [SharedPreferences].
class ThemeProvider extends ChangeNotifier {
  static const String _themeModeKey = 'app_theme_mode';

  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;

  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;

  /// Memuat preferensi tema tersimpan saat aplikasi dimulai.
  Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeModeKey);
      _themeMode = _parseThemeMode(saved);
    } catch (_) {
      _themeMode = ThemeMode.system;
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Mengubah tema dan menyimpannya secara persisten ke perangkat.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    final previousMode = _themeMode;
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString(_themeModeKey, mode.name);
      if (!saved) {
        throw Exception('SharedPreferences gagal menyimpan tema.');
      }
    } catch (e) {
      _themeMode = previousMode;
      notifyListeners();
      throw Exception('Gagal menyimpan tema: $e');
    }
  }

  ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
