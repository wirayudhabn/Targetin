import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/data/database_helper.dart';
import 'package:kalkulator_ipk/providers/auth_provider.dart';
import 'package:kalkulator_ipk/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthProvider dengan FakeAuthService', () {
    test('Masuk dengan Google berhasil mengubah status menjadi authenticated', () async {
      final auth = AuthProvider(authService: FakeAuthService());
      await auth.initialize();
      expect(auth.status, AuthStatus.unauthenticated);

      final success = await auth.signInWithGoogle();
      expect(success, isTrue);
      expect(auth.status, AuthStatus.authenticated);
      expect(auth.user?.email, 'mahasiswa@gmail.com');
      expect(auth.activeAccountUid, 'google-uid-1');
    });

    test('Login Google dibatalkan menghasilkan status error dengan pesan jelas', () async {
      final fake = FakeAuthService()..shouldCancelGoogle = true;
      final auth = AuthProvider(authService: fake);

      final success = await auth.signInWithGoogle();
      expect(success, isFalse);
      expect(auth.status, AuthStatus.error);
      expect(auth.errorMessage, 'Login Google dibatalkan.');
    });

    test('Login Google gagal karena jaringan menyimpan pesan error bahasa Indonesia', () async {
      final fake = FakeAuthService()
        ..nextError = const AuthException(
          AuthFailureReason.network,
          'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
        );
      final auth = AuthProvider(authService: fake);

      final success = await auth.signInWithGoogle();
      expect(success, isFalse);
      expect(auth.status, AuthStatus.error);
      expect(auth.errorMessage, contains('koneksi internet'));
    });

    test('Masuk dan daftar dengan Email berhasil mengautentikasi pengguna', () async {
      final auth = AuthProvider(authService: FakeAuthService());

      final loginOk = await auth.signInWithEmail(
        email: 'budi@kampus.ac.id',
        password: 'password123',
      );
      expect(loginOk, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.user?.email, 'budi@kampus.ac.id');

      await auth.signOut();
      expect(auth.status, AuthStatus.unauthenticated);
      expect(auth.user, isNull);

      final regOk = await auth.registerWithEmail(
        email: 'ani@kampus.ac.id',
        password: 'password123',
        displayName: 'Ani Putri',
      );
      expect(regOk, isTrue);
      expect(auth.user?.displayName, 'Ani Putri');
    });

    test('Mode Tamu dan pemisahan nama database per akun', () async {
      final auth = AuthProvider(authService: FakeAuthService());
      await auth.continueAsGuest();

      expect(auth.status, AuthStatus.guest);
      expect(auth.isGuest, isTrue);
      expect(auth.activeAccountUid, isNull);

      expect(
        DatabaseHelper.databaseNameForAccount(null),
        DatabaseHelper.databaseName,
      );
      expect(
        DatabaseHelper.databaseNameForAccount('google-uid-1'),
        'targetin_google-uid-1.db',
      );
    });
  });
}
