# GAP: PRD vs Kode (Kalkulator IPK dan Rencana Studi)
Dibuat 18 Desember 2026 dari pembacaan kode. `flutter analyze` dan `flutter test` belum dijalankan.

## Ringkasan
Semua kebutuhan Wajib ada di kode dan konsisten dengan spec. Selisih yang ditemukan kecil dan sebagian besar bersifat kerapian, bukan fungsi.

## Selisih
| ID | Kebutuhan | Kondisi di kode | Status | Tindakan yang diusulkan | Usaha |
|----|-----------|-----------------|--------|-------------------------|-------|
| G-01 | NFR-03 tanpa angka ajaib | `lib/screens/target_simulation_screen.dart`: slider SKS `max: 24`, `divisions: 23` (baris ~171-172) dan cadangan `?? 20` (baris ~67, 71). Tidak ikut berubah jika batas SKS diubah di `grading_rules.dart`. | Menyimpang | Ambil maksimum dari `GradingRules.creditLimitRules.first.maxCredits`, hitung `divisions` darinya, dan beri konstanta bernama untuk SKS bawaan. Tambah satu tes bila memungkinkan. | Kecil |
| G-02 | Kriteria Selesai: screenshot | README menautkan 5 gambar di `docs/screenshots/`, folder itu tidak ada. | Belum | Ambil screenshot dari emulator atau HP, simpan dengan nama yang dirujuk README. | Kecil (manual) |
| G-03 | NFR-06 / aturan dependensi | `pubspec.yaml` memakai `material_ui: ^1.1.0`, diimpor di 13 file. Tidak ada di spec dan bertentangan dengan aturan "jangan tambah dependensi tanpa bertanya". | Perlu konfirmasi | Pastikan alasan dan bahwa `flutter pub get` sukses di mesin bersih; jika tidak perlu, kembalikan ke `package:flutter/material.dart`. | Sedang |
| G-04 | Identitas app | `description` masih "A new Flutter project."; `android:label` = `kalkulator_ipk`; application ID `com.example.kalkulator_ipk`. | Belum rapi | Ganti description dan label menjadi "Kalkulator IPK". Application ID boleh dibiarkan untuk tugas kuliah. | Kecil |
| G-05 | NFR-07 platform | `main.dart` tidak menginisialisasi sqflite untuk desktop/web, tetapi folder platform itu ada. README tidak menyebut target. | Sebagian | Tulis di README bahwa target adalah Android. | Kecil |
| G-06 | FR-15 predikat | Tidak ada di kode. | Belum (opsional) | Lewati, atau tambah tabel predikat di `grading_rules.dart` bila waktu cukup. | Sedang |
| G-07 | NFR-05 cakupan tes | 26 tes: 16 logika, 9 data/validator/provider, 1 widget (empty state). Layar lain belum diuji. Simulasi punya 4 tes termasuk contoh dosen. | Sebagian | Tambah tes simulasi dengan SKS lama berbeda dan tes `getMaxCredits` untuk batas 2,50 dan 2,00 lewat jalur provider. | Sedang |
| G-08 | Workflow `.agents` | Teks workflow menyebut `.agent/rules/...` padahal foldernya `.agents`. | Menyimpang | Perbaiki ejaan di keempat file `tahap-*.md`. | Kecil |
| G-09 | NFR-04 / tes lulus | Belum diverifikasi. | Belum diverifikasi | Jalankan `flutter analyze` dan `flutter test`, catat hasil di `STATUS.md`. | Kecil |

## Catatan, bukan selisih
- Simulasi memakai IPK lama yang dibulatkan 2 desimal. Pada pengujian ulang 168.608 skenario acak, IPK akhir yang dibulatkan selalu mencapai target. IPK eksak bisa sedikit di bawah target (contoh 2,3798 untuk target 2,38) tetapi tampil sebagai 2,38.
- FR-01 sampai FR-14 sesuai dengan kode dan tes yang dirujuk di `STATUS.md`.

## Urutan pengerjaan yang disarankan
G-09, G-01, G-03, G-04, G-02, G-05, G-08, lalu G-07. Satu commit per item.
