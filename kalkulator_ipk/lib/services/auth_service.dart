import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';

/// Data ringkas pengguna yang sedang masuk (hanya profil dasar, tanpa token).
class AuthUser {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
  });

  /// Inisial nama untuk avatar ketika foto profil tidak tersedia.
  String get initials {
    final source = (displayName?.trim().isNotEmpty == true)
        ? displayName!.trim()
        : (email?.trim().isNotEmpty == true ? email!.trim() : 'M');
    return source[0].toUpperCase();
  }
}

/// Jenis kegagalan autentikasi agar UI dapat menampilkan pesan bahasa Indonesia.
enum AuthFailureReason {
  canceled,
  network,
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  failed,
}

class AuthException implements Exception {
  final AuthFailureReason reason;
  final String message;

  const AuthException(this.reason, this.message);

  @override
  String toString() => message;
}

/// Kontrak layanan autentikasi agar implementasi Firebase mudah diganti dengan
/// [FakeAuthService] saat pengujian otomatis.
abstract class AuthService {
  Stream<AuthUser?> get authStateChanges;
  AuthUser? get currentUser;

  /// Masuk dengan akun Google. Mengembalikan `null` jika dibatalkan pengguna.
  Future<AuthUser?> signInWithGoogle();

  /// Masuk dengan email dan kata sandi.
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Daftar akun baru dengan email dan kata sandi.
  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  Future<void> signOut();
}

/// Implementasi [AuthService] menggunakan Firebase Auth dan Google Sign-In v7.
class FirebaseAuthService implements AuthService {
  final fb.FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  FirebaseAuthService({
    fb.FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  }) : _firebaseAuth = firebaseAuth ?? fb.FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  AuthUser? _mapUser(fb.User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_mapUser);

  @override
  AuthUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Future<AuthUser?> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException(
          AuthFailureReason.failed,
          'Gagal masuk dengan Google: token identitas tidak tersedia.',
        );
      }

      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _firebaseAuth.signInWithCredential(credential);
      return _mapUser(userCred.user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw AuthException(
        AuthFailureReason.failed,
        'Gagal masuk dengan Google (${e.code.name}). Coba lagi.',
      );
    } on fb.FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        AuthFailureReason.failed,
        'Gagal masuk dengan Google. Periksa koneksi internet dan coba lagi.',
      );
    }
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final mapped = _mapUser(userCred.user);
      if (mapped == null) {
        throw const AuthException(
          AuthFailureReason.failed,
          'Gagal memuat profil akun setelah masuk.',
        );
      }
      return mapped;
    } on fb.FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final userCred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final trimmedName = displayName?.trim();
      if (trimmedName != null && trimmedName.isNotEmpty) {
        await userCred.user?.updateDisplayName(trimmedName);
        await userCred.user?.reload();
      }
      final mapped = _mapUser(_firebaseAuth.currentUser ?? userCred.user);
      if (mapped == null) {
        throw const AuthException(
          AuthFailureReason.failed,
          'Gagal memuat profil akun setelah mendaftar.',
        );
      }
      return mapped;
    } on fb.FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await _googleSignIn.signOut();
      }
    } finally {
      await _firebaseAuth.signOut();
    }
  }

  AuthException _mapFirebaseError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return const AuthException(
          AuthFailureReason.network,
          'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
        );
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return const AuthException(
          AuthFailureReason.invalidCredentials,
          'Email atau kata sandi tidak valid.',
        );
      case 'email-already-in-use':
        return const AuthException(
          AuthFailureReason.emailAlreadyInUse,
          'Email ini sudah terdaftar. Silakan masuk dengan akun Anda.',
        );
      case 'weak-password':
        return const AuthException(
          AuthFailureReason.weakPassword,
          'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.',
        );
      default:
        return const AuthException(
          AuthFailureReason.failed,
          'Gagal masuk ke akun. Silakan coba beberapa saat lagi.',
        );
    }
  }
}

/// Layanan autentikasi aman ketika konfigurasi Firebase tidak tersedia.
class UnavailableAuthService implements AuthService {
  const UnavailableAuthService();

  @override
  Stream<AuthUser?> get authStateChanges => Stream<AuthUser?>.value(null);

  @override
  AuthUser? get currentUser => null;

  AuthException get _unavailableError => const AuthException(
    AuthFailureReason.failed,
    'Autentikasi belum dikonfigurasi. Gunakan Mode Tamu untuk melanjutkan.',
  );

  @override
  Future<AuthUser?> signInWithGoogle() async {
    throw _unavailableError;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    throw _unavailableError;
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    throw _unavailableError;
  }

  @override
  Future<void> signOut() async {}
}

/// Implementasi palsu [AuthService] untuk unit test dan widget test tanpa
/// memerlukan koneksi Firebase.
class FakeAuthService implements AuthService {
  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _user;
  bool shouldCancelGoogle = false;
  AuthException? nextError;
  Exception? signOutError;
  bool clearUserBeforeSignOutError = false;

  FakeAuthService({AuthUser? initialUser}) : _user = initialUser;

  @override
  Stream<AuthUser?> get authStateChanges => _authStateController.stream;

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<AuthUser?> signInWithGoogle() async {
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
    if (shouldCancelGoogle) {
      return null;
    }
    _user = const AuthUser(
      uid: 'google-uid-1',
      email: 'mahasiswa@gmail.com',
      displayName: 'Mahasiswa Targetin',
    );
    _authStateController.add(_user);
    return _user;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
    _user = AuthUser(
      uid: 'email-uid-1',
      email: email.trim(),
      displayName: email.split('@').first,
    );
    _authStateController.add(_user);
    return _user!;
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
    _user = AuthUser(
      uid: 'email-uid-new',
      email: email.trim(),
      displayName: (displayName?.trim().isNotEmpty == true)
          ? displayName!.trim()
          : email.split('@').first,
    );
    _authStateController.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    if (signOutError != null) {
      if (clearUserBeforeSignOutError) {
        _user = null;
      }
      throw signOutError!;
    }
    _user = null;
    _authStateController.add(null);
  }

  void emitAuthState(AuthUser? user) {
    _user = user;
    _authStateController.add(user);
  }
}
