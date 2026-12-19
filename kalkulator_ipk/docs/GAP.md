# GAP: PRD vs Kode (Targetin — Kalkulator IPK dan Rencana Studi)
Diperbarui 19 Desember 2026. `flutter analyze`, `flutter test`, dan build Android/Web dijalankan setelah seluruh perubahan.

## Ringkasan
Semua kebutuhan Wajib ada di kode dan konsisten dengan spec. Selisih yang ditemukan kecil dan sebagian besar bersifat kerapian, bukan fungsi.

## Selisih
| ID | Kebutuhan | Kondisi di kode | Status | Tindakan yang diusulkan | Usaha |
|----|-----------|-----------------|--------|-------------------------|-------|
| G-01 | NFR-03 tanpa angka ajaib | `lib/screens/target_simulation_screen.dart`: slider SKS mengambil `max` dari `GradingRules.creditLimitRules.first.maxCredits`, `divisions` dihitung darinya, dan SKS bawaan memakai konstanta `_defaultNextCredits = 20`. Ditambah widget test di `test/widget_test.dart`. | Selesai | Sudah diperbaiki di Fase 1. | Kecil |
| G-02 | Kriteria Selesai: screenshot | README menautkan 5 gambar di `docs/screenshots/`, folder itu belum ada. | Belum (manual) | Ambil screenshot dari emulator atau HP setelah UI & login selesai (Fase 5). | Kecil (manual) |
| G-03 | NFR-06 / aturan dependensi | `pubspec.yaml` memakai `material_ui: ^1.1.0` (ter-resolve `1.12.0`), diimpor di 13 file (`main.dart`, `theme_provider.dart`, `app_theme.dart`, 6 layar, 3 widget). | Perlu konfirmasi | Dibiarkan di Fase 1 sesuai instruksi; ubah ke `package:flutter/material.dart` hanya jika disetujui. | Sedang |
| G-04 | Identitas app | `description` di `pubspec.yaml`, `android:label`, `title` MaterialApp, `applicationId`, `namespace`, paket Kotlin `MainActivity`, serta ikon launcher & logo sudah diubah ke **Targetin** (`com.wirayudha.targetin`). | Selesai | Sudah diperbaiki di Fase 1 & Fase 2. | Kecil |
| G-05 | NFR-07 platform | `README.md` sudah menegaskan target platform Android saja. | Selesai | Sudah diperbaiki di Fase 1. | Kecil |
| G-06 | FR-15 predikat | Aturan predikat (`predicateRules`, `getPredicate`) sudah ditambahkan di `lib/services/grading_rules.dart` dan tampil sebagai badge di Kartu Hero IPK. | Selesai | Sudah diuji di `test/predicate_test.dart`. | Kecil |
| G-07 | NFR-05 cakupan tes | 50 tes mencakup logika, data, validator, provider, autentikasi, transaksi, CSV, dan widget. | Memadai | Suite otomatis diperluas untuk fallback Firebase, rollback transaksi, retry akun, CSV kompleks, dan pergantian tema. | Sedang |
| G-08 | Workflow `.agents` | `.agent/` di `.agents/workflows/tahap-logika.md` sudah diperbaiki menjadi `.agents/`. | Selesai | Sudah diperbaiki di Fase 1. | Kecil |
| G-09 | NFR-04 / tes lulus | Sudah diverifikasi dengan `flutter analyze` dan `flutter test`. | Selesai | Hasil dicatat di `STATUS.md`. | Kecil |

## Catatan, bukan selisih
- Simulasi memakai IPK lama yang dibulatkan 2 desimal. Pada pengujian ulang 168.608 skenario acak, IPK akhir yang dibulatkan selalu mencapai target. IPK eksak bisa sedikit di bawah target (contoh 2,3798 untuk target 2,38) tetapi tampil sebagai 2,38.
- FR-01 sampai FR-14 sesuai dengan kode dan tes yang dirujuk di `STATUS.md`.

## Urutan pengerjaan yang disarankan
G-09, G-01, G-03, G-04, G-02, G-05, G-08, lalu G-07. Satu commit per item.
