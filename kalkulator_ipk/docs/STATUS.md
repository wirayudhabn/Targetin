# STATUS: jejak PRD ke kode dan tes
Diperbarui 18 Desember 2026 (Fase 1). `flutter analyze` dan `flutter test` sudah dijalankan.

| ID | Kebutuhan | File kode | Tes | Status |
|----|-----------|-----------|-----|--------|
| FR-01 | CRUD semester | `lib/providers/study_provider.dart`, `lib/data/study_repository.dart`, `lib/screens/semester_list_screen.dart` | `study_data_and_provider_test.dart`: CRUD; validasi nama semester | Sesuai |
| FR-02 | CRUD mata kuliah | `study_provider.dart`, `semester_detail_screen.dart` | CRUD; validasi SKS dan nilai huruf | Sesuai |
| FR-03 | IPS per semester | `lib/services/gpa_calculator.dart` (`calculateIps`) | Contoh 1; pembulatan 3,375 -> 3,38; semester kosong; semua E | Sesuai |
| FR-04 | IPK kumulatif | `gpa_calculator.dart` (`calculateIpk`) | IPK lintas beberapa semester | Sesuai |
| FR-05 | Batas SKS | `gpa_calculator.dart` (`getMaxCredits`), `grading_rules.dart` | Contoh 2; batas tepat 3,00/2,50/2,00; 2,99; 1,99 | Sesuai |
| FR-06 | Simulasi target | `gpa_calculator.dart` (`simulateTargetIps`), `target_simulation_screen.dart` | Contoh 3; target > 4,00; sudah tercapai; ceil; widget test slider SKS (`GradingRules`) | Sesuai |
| FR-07 | Grafik IPS | `lib/screens/gpa_chart_screen.dart` | Tidak ada tes khusus | Sesuai (tanpa tes) |
| FR-08 | Dashboard | `lib/screens/dashboard_screen.dart`, `study_provider.dart` (`ipsTrend`) | Widget test (empty state) | Sesuai |
| FR-09 | Validasi form | `lib/services/input_validator.dart` | 4 tes validator | Sesuai |
| FR-10 | Hapus + Undo | `confirm_delete_dialog.dart`, `semester_list_screen.dart`, `semester_detail_screen.dart` | Tidak ada tes UI | Sesuai (tanpa tes) |
| FR-11 | Tema | `lib/providers/theme_provider.dart`, `settings_screen.dart` | Tidak ada tes khusus | Sesuai (tanpa tes) |
| FR-12 | Persistensi + cascade | `lib/data/database_helper.dart` | CRUD; cascade; status error saat DB gagal | Sesuai |
| FR-13 | Chip warna nilai | `lib/widgets/grade_chip.dart`, `lib/theme/app_theme.dart` | Tidak ada | Sesuai (tanpa tes) |
| FR-14 | Aturan di Pengaturan | `settings_screen.dart` membaca `GradingRules` | Tidak ada | Sesuai |
| FR-15 | Predikat kelulusan | - | - | Belum (opsional) |
| NFR-01 | Loading/empty/error di tiap layar | `lib/widgets/state_views.dart`; cabang `isLoading`/`hasError` di 5 layar utama | Widget test (empty), tes provider (error) | Sesuai |
| NFR-02 | Logika Dart murni | `lib/services/` tanpa impor Flutter | - | Sesuai |
| NFR-03 | Tanpa angka ajaib | `lib/services/grading_rules.dart`, `target_simulation_screen.dart` | Widget test slider SKS | Sesuai |
| NFR-04 | `flutter analyze` bersih | - | - | Sesuai (No issues found!) |
| NFR-05 | Tes otomatis | `test/` (27 tes) | - | Sesuai (27/27 lulus) |

## Pemeriksaan yang harus dijalankan pemilik (Git Bash)
```bash
flutter analyze
flutter test
```
Catat hasilnya di bawah ini.

| Tanggal | analyze | test | Catatan |
|---------|---------|------|---------|
| 2026-12-18 | No issues found! | 27/27 passed | Fase 0 (26/26) & Fase 1 (27/27) |
