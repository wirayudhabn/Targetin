import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';

/// Status autentikasi aplikasi untuk menentukan gerbang Login vs Beranda.
enum AuthStatus { loading, unauthenticated, authenticated, guest, error }

/// Mengelola status login (Google, Email/Password, atau Tamu) dan menyimpan
/// preferensi mode tamu di SharedPreferences.
class AuthProvider extends ChangeNotifier {
  static const String _guestModeKey = 'auth_guest_mode';

  final AuthService _authService;
  StreamSubscription<AuthUser?>? _authStateSubscription;

  AuthStatus _status = AuthStatus.loading;
  AuthUser? _user;
  String? _errorMessage;

  AuthProvider({AuthService? authService})
    : _authService = authService ?? FirebaseAuthService();

  AuthStatus get status => _status;
  AuthUser? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;
  bool get isGuest => _status == AuthStatus.guest;

  /// Kunci unik untuk memisahkan file SQLite lokal per akun (`uid`) atau tamu (`null`).
  String? get activeAccountUid => isAuthenticated ? _user!.uid : null;

  /// Memuat status sesi terakhir (akun aktif atau mode tamu).
  Future<void> initialize() async {
    _status = AuthStatus.loading;
    _user = null;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authStateSubscription?.cancel();
      _authStateSubscription = _authService.authStateChanges.listen(
        _handleAuthStateChange,
        onError: (_) {
          _user = null;
          _status = AuthStatus.unauthenticated;
          _errorMessage = null;
          notifyListeners();
        },
      );
      final current = _authService.currentUser;
      if (current != null) {
        _user = current;
        _status = AuthStatus.authenticated;
      } else {
        final prefs = await SharedPreferences.getInstance();
        final isGuestSaved = prefs.getBool(_guestModeKey) ?? false;
        _status = isGuestSaved ? AuthStatus.guest : AuthStatus.unauthenticated;
      }
    } catch (_) {
      _user = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  void _handleAuthStateChange(AuthUser? user) {
    if (user != null) {
      _user = user;
      _status = AuthStatus.authenticated;
      _errorMessage = null;
    } else if (_status != AuthStatus.guest) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = null;
    }
    notifyListeners();
  }

  /// Masuk dengan akun Google. Mengembalikan `true` jika berhasil masuk.
  Future<bool> signInWithGoogle() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final signedInUser = await _authService.signInWithGoogle();
      if (signedInUser == null) {
        _status = AuthStatus.error;
        _errorMessage = 'Login Google dibatalkan.';
        notifyListeners();
        return false;
      }
      await _setGuestFlag(false);
      _user = signedInUser;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _status = AuthStatus.error;
      _errorMessage = 'Gagal masuk dengan Google. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Masuk dengan email dan kata sandi.
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final signedInUser = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      await _setGuestFlag(false);
      _user = signedInUser;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _status = AuthStatus.error;
      _errorMessage = 'Gagal masuk dengan email. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Mendaftar akun baru dengan email dan kata sandi.
  Future<bool> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final createdUser = await _authService.registerWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      await _setGuestFlag(false);
      _user = createdUser;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _status = AuthStatus.error;
      _errorMessage = 'Gagal mendaftar akun baru. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Melanjutkan sebagai tamu (offline, memakai database lokal bawaan).
  Future<void> continueAsGuest() async {
    _errorMessage = null;
    try {
      await _setGuestFlag(true);
      _user = null;
      _status = AuthStatus.guest;
      notifyListeners();
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Gagal menyimpan Mode Tamu: $e';
      notifyListeners();
    }
  }

  /// Keluar dari akun aktif atau mode tamu dan kembali ke layar masuk.
  Future<void> signOut() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    Object? signOutError;
    try {
      await _authService.signOut();
    } catch (e) {
      signOutError = e;
    }
    try {
      await _setGuestFlag(false);
    } catch (e) {
      _errorMessage = 'Sesi dibersihkan, tetapi preferensi gagal disimpan: $e';
    }
    if (signOutError != null) {
      try {
        if (_authService.currentUser == null) {
          _user = null;
          _status = AuthStatus.unauthenticated;
          _errorMessage =
              'Akun berhasil keluar, tetapi sesi Google belum dibersihkan.';
          notifyListeners();
          return;
        }
      } catch (_) {
        // Pertahankan status error jika sesi Firebase tidak dapat diperiksa.
      }
      _status = AuthStatus.error;
      _errorMessage = 'Gagal keluar dari akun: $signOutError';
      notifyListeners();
      return;
    }
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<void> _setGuestFlag(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setBool(_guestModeKey, value);
    if (!saved) {
      throw Exception('SharedPreferences gagal menyimpan preferensi akun.');
    }
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}
