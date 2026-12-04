import 'package:flutter_test/flutter_test.dart';
import 'package:kalkulator_ipk/data/database_helper.dart';
import 'package:kalkulator_ipk/data/study_repository.dart';
import 'package:kalkulator_ipk/main.dart';
import 'package:kalkulator_ipk/providers/study_provider.dart';
import 'package:kalkulator_ipk/providers/theme_provider.dart';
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
    });

    await tester.pumpWidget(
      KalkulatorIpkApp(
        studyProvider: studyProvider,
        themeProvider: themeProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kalkulator IPK'), findsOneWidget);
    expect(find.text('Belum Ada Data Studi'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Semester'), findsOneWidget);
    expect(find.text('Simulasi'), findsOneWidget);
    expect(find.text('Grafik'), findsOneWidget);

    await tester.runAsync(() async {
      await dbHelper.close();
    });
  });
}
