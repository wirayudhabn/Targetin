import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/data/database_helper.dart';
import 'package:kalkulator_ipk/data/study_repository.dart';
import 'package:kalkulator_ipk/main.dart';
import 'package:kalkulator_ipk/providers/auth_provider.dart';
import 'package:kalkulator_ipk/providers/study_provider.dart';
import 'package:kalkulator_ipk/providers/theme_provider.dart';
import 'package:kalkulator_ipk/screens/target_simulation_screen.dart';
import 'package:kalkulator_ipk/screens/semester_list_screen.dart';
import 'package:kalkulator_ipk/services/auth_service.dart';
import 'package:kalkulator_ipk/services/grading_rules.dart';
import 'package:kalkulator_ipk/theme/app_theme.dart';
import 'package:kalkulator_ipk/widgets/targetin_splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('Aplikasi menampilkan Dashboard empty state dan navigasi tab', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    late DatabaseHelper dbHelper;
    late StudyProvider studyProvider;
    late ThemeProvider themeProvider;
    late AuthProvider authProvider;

    await tester.runAsync(() async {
      dbHelper = DatabaseHelper.forTesting(
        databaseFactory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      studyProvider = StudyProvider(
        repository: StudyRepository(dbHelper: dbHelper),
      );
      await studyProvider.loadSemesters();

      themeProvider = ThemeProvider();
      await themeProvider.loadTheme();

      authProvider = AuthProvider(authService: FakeAuthService());
      await authProvider.continueAsGuest();
    });

    await tester.pumpWidget(
      KalkulatorIpkApp(
        studyProvider: studyProvider,
        themeProvider: themeProvider,
        authProvider: authProvider,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Targetin'), findsOneWidget);
    expect(find.text('Belum Ada Data Studi'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Semester'), findsOneWidget);
    expect(find.text('Simulasi'), findsOneWidget);
    expect(find.text('Grafik'), findsOneWidget);

    await tester.runAsync(() async {
      await dbHelper.close();
    });
  });

  testWidgets(
    'Slider SKS pada Simulasi membaca batas maksimum dari GradingRules',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      late DatabaseHelper dbHelper;
      late StudyProvider studyProvider;
      late ThemeProvider themeProvider;

      await tester.runAsync(() async {
        dbHelper = DatabaseHelper.forTesting(
          databaseFactory: databaseFactoryFfi,
          path: inMemoryDatabasePath,
        );
        studyProvider = StudyProvider(
          repository: StudyRepository(dbHelper: dbHelper),
        );
        await studyProvider.loadSemesters();
        await studyProvider.addSemester('Semester 1');
        final semesterId = studyProvider.semesters.first.id!;
        await studyProvider.addCourse(
          semesterId: semesterId,
          name: 'Algoritma',
          credits: 3,
          grade: 'A',
        );

        themeProvider = ThemeProvider();
        await themeProvider.loadTheme();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<StudyProvider>.value(
            value: studyProvider,
            child: const TargetSimulationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final sliders = tester.widgetList<Slider>(find.byType(Slider)).toList();
      expect(sliders.length, 2);
      final creditSlider = sliders[1];
      final expectedMax = GradingRules.creditLimitRules.first.maxCredits;
      expect(creditSlider.max, expectedMax.toDouble());
      expect(creditSlider.divisions, expectedMax - 1);

      await tester.runAsync(() async {
        await dbHelper.close();
      });
    },
  );

  testWidgets('Nama semester tetap terlihat saat tema berubah', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    late DatabaseHelper dbHelper;
    late StudyProvider studyProvider;
    late AuthProvider authProvider;

    await tester.runAsync(() async {
      dbHelper = DatabaseHelper.forTesting(
        databaseFactory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      studyProvider = StudyProvider(
        repository: StudyRepository(dbHelper: dbHelper),
      );
      await studyProvider.loadSemesters();
      await studyProvider.addSemester('Semester Gelap Terang');

      authProvider = AuthProvider(authService: FakeAuthService());
      await authProvider.continueAsGuest();
    });

    await tester.pumpWidget(
      KalkulatorIpkApp(
        studyProvider: studyProvider,
        authProvider: authProvider,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();
    final themeProvider = Provider.of<ThemeProvider>(
      tester.element(find.byType(MaterialApp)),
      listen: false,
    );
    await themeProvider.setThemeMode(ThemeMode.dark);
    expect(themeProvider.themeMode, ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.text('Semester'));
    await tester.pumpAndSettle();
    final semesterNameFinder = find.descendant(
      of: find.byType(SemesterListScreen),
      matching: find.text('Semester Gelap Terang'),
    );
    final darkText = tester.widget<Text>(semesterNameFinder);
    expect(darkText.style?.color, AppTheme.darkTheme.colorScheme.onSurface);

    await themeProvider.setThemeMode(ThemeMode.light);
    expect(themeProvider.themeMode, ThemeMode.light);
    await tester.pumpAndSettle();
    final lightText = tester.widget<Text>(semesterNameFinder);
    expect(lightText.style?.color, AppTheme.lightTheme.colorScheme.onSurface);

    await tester.runAsync(() async {
      await dbHelper.close();
    });
  });

  testWidgets('Layar Login menampilkan opsi Google, Email, dan Mode Tamu', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final authProvider = AuthProvider(authService: FakeAuthService());
    await tester.runAsync(() async {
      await authProvider.initialize();
    });

    await tester.pumpWidget(
      KalkulatorIpkApp(authProvider: authProvider, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Targetin'), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Lanjut tanpa akun (Mode Tamu)'), findsOneWidget);

    final loginScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(
      loginScaffold.backgroundColor,
      AppTheme.lightTheme.colorScheme.surface,
    );
    final loginButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Masuk'),
    );
    expect(
      loginButton.style?.backgroundColor?.resolve(<WidgetState>{}),
      AppTheme.lightTheme.colorScheme.primary,
    );
  });

  testWidgets(
    'Splash screen Targetin menjalankan animasi lalu memanggil onFinished',
    (WidgetTester tester) async {
      var finished = false;
      await tester.pumpWidget(
        MaterialApp(
          home: TargetinSplashScreen(onFinished: () => finished = true),
        ),
      );

      expect(find.text('Targetin'), findsOneWidget);
      expect(find.text('Kalkulator IPK & Rencana Studi'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1700));
      await tester.pump(const Duration(milliseconds: 300));
      expect(finished, isTrue);
    },
  );
}
