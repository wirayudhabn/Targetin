import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/study_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/state_views.dart';
import 'widgets/targetin_splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Jika google-services.json belum terpasang, aplikasi tetap bisa masuk Mode Tamu.
  }
  runApp(const KalkulatorIpkApp());
}

/// Root widget aplikasi Targetin (Kalkulator IPK dan Rencana Studi).
class KalkulatorIpkApp extends StatefulWidget {
  final StudyProvider? studyProvider;
  final ThemeProvider? themeProvider;
  final AuthProvider? authProvider;
  final bool showSplash;

  const KalkulatorIpkApp({
    super.key,
    this.studyProvider,
    this.themeProvider,
    this.authProvider,
    this.showSplash = true,
  });

  @override
  State<KalkulatorIpkApp> createState() => _KalkulatorIpkAppState();
}

class _KalkulatorIpkAppState extends State<KalkulatorIpkApp> {
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
  }

  void _finishSplash() {
    if (!mounted || !_showingSplash) return;
    setState(() {
      _showingSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => widget.authProvider ?? (AuthProvider()..initialize()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, StudyProvider>(
          create: (_) => widget.studyProvider ?? StudyProvider(),
          update: (_, auth, study) {
            final provider = study ?? StudyProvider();
            if (auth.isAuthenticated || auth.isGuest) {
              provider.syncAccount(auth.activeAccountUid);
            }
            return provider;
          },
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => widget.themeProvider ?? (ThemeProvider()..loadTheme()),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Targetin',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.themeMode,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _showingSplash
                  ? TargetinSplashScreen(
                      key: const ValueKey('splash'),
                      onFinished: _finishSplash,
                    )
                  : const _AuthGate(key: ValueKey('auth_gate')),
            ),
          );
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    switch (auth.status) {
      case AuthStatus.loading:
        return const Scaffold(
          body: LoadingStateView(message: 'Memeriksa sesi akun...'),
        );
      case AuthStatus.authenticated:
      case AuthStatus.guest:
        return const HomeShell();
      case AuthStatus.unauthenticated:
      case AuthStatus.error:
        return const LoginScreen();
    }
  }
}
