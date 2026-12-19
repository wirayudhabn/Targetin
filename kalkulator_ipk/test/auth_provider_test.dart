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
    test(
      'Masuk dengan Google berhasil mengubah status menjadi authenticated',
      () async {
        final auth = AuthProvider(authService: FakeAuthService());
        await auth.initialize();
        expect(auth.status, AuthStatus.unauthenticated);

        final success = await auth.signInWithGoogle();
        expect(success, isTrue);
        expect(auth.status, AuthStatus.authenticated);
        expect(auth.user?.email, 'mahasiswa@gmail.com');
        expect(auth.activeAccountUid, 'google-uid-1');
      },
    );

    test(
      'Login Google dibatalkan menghasilkan status error dengan pesan jelas',
      () async {
        final fake = FakeAuthService()..shouldCancelGoogle = true;
        final auth = AuthProvider(authService: fake);

        final success = await auth.signInWithGoogle();
        expect(success, isFalse);
        expect(auth.status, AuthStatus.error);
        expect(auth.errorMessage, 'Login Google dibatalkan.');
      },
    );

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

    test(
      'Masuk dan daftar dengan Email berhasil mengautentikasi pengguna',
      () async {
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
      },
    );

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

    test('Memantau perubahan sesi autentikasi dari authStateChanges', () async {
      final fake = FakeAuthService();
      final auth = AuthProvider(authService: fake);
      await auth.initialize();

      fake.emitAuthState(
        const AuthUser(
          uid: 'external-uid',
          email: 'external@gmail.com',
          displayName: 'Sesi Eksternal',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(auth.status, AuthStatus.authenticated);
      expect(auth.activeAccountUid, 'external-uid');

      fake.emitAuthState(null);
      await Future<void>.delayed(Duration.zero);
      expect(auth.status, AuthStatus.unauthenticated);
      expect(auth.user, isNull);
    });

    test(
      'Layanan Firebase tidak tersedia tetap memungkinkan Mode Tamu',
      () async {
        final auth = AuthProvider(authService: const UnavailableAuthService());

        await auth.initialize();
        await auth.continueAsGuest();

        expect(auth.status, AuthStatus.guest);
        expect(auth.activeAccountUid, isNull);
      },
    );

    test(
      'Gagal keluar mempertahankan status error dan sesi pengguna',
      () async {
        final fake = FakeAuthService();
        final auth = AuthProvider(authService: fake);
        await auth.signInWithGoogle();
        fake.signOutError = Exception('Firebase tidak dapat keluar');

        await auth.signOut();

        expect(auth.status, AuthStatus.error);
        expect(auth.errorMessage, contains('Gagal keluar'));
        expect(auth.user?.uid, 'google-uid-1');
      },
    );

    test(
      'Logout Firebase berhasil tetap bersihkan status walau Google gagal',
      () async {
        final fake = FakeAuthService()
          ..signOutError = Exception('Google gagal dibersihkan')
          ..clearUserBeforeSignOutError = true;
        final auth = AuthProvider(authService: fake);
        await auth.signInWithGoogle();

        await auth.signOut();

        expect(auth.status, AuthStatus.unauthenticated);
        expect(auth.user, isNull);
        expect(auth.errorMessage, contains('Akun berhasil keluar'));
      },
    );
  });
}
