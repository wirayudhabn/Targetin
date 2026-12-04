import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/study_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KalkulatorIpkApp());
}

/// Root widget aplikasi Kalkulator IPK dan Rencana Studi.
class KalkulatorIpkApp extends StatelessWidget {
  final StudyProvider? studyProvider;
  final ThemeProvider? themeProvider;

  const KalkulatorIpkApp({
    super.key,
    this.studyProvider,
    this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<StudyProvider>(
          create: (_) => studyProvider ?? (StudyProvider()..loadSemesters()),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => themeProvider ?? (ThemeProvider()..loadTheme()),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Kalkulator IPK dan Rencana Studi',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: theme.themeMode,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
