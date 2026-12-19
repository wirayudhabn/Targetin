# PRD: Targetin (Kalkulator IPK dan Rencana Studi)
Versi: 1.1 | Tanggal: 18 Desember 2026 | Pemilik: I Putu Wirayudha Brahmananda (NIM 2401020059, sesuai README) | Status: Diperbarui untuk Targetin (Branding, UI/UX, & Login Opsional)

> PRD ini disusun dari kode, `README.md`, dan `docs/spec.md` yang ada. Isinya menggambarkan aplikasi sebagaimana dibangun. Bagian yang tidak bisa dipastikan dari kode ditandai di bagian 11.

## 1. Ringkasan
Aplikasi mobile Flutter untuk mahasiswa mencatat nilai mata kuliah per semester, menghitung IPS dan IPK, menentukan batas SKS semester berikutnya, melihat tren IPS dalam grafik, dan mensimulasikan IPS minimal agar IPK mencapai target. Dibuat untuk UAS Pemrograman Mobile (IF23P1903), dikerjakan individu.

## 2. Target Pengguna
Mahasiswa S1 yang memakai skala nilai 4,0 dengan huruf A, B+, B, C+, C, D, E dan aturan batas SKS berdasarkan IPS. Dipakai di HP Android, tanpa akun dan tanpa internet.

## 3. User Stories
| ID | Sebagai | Saya ingin | Agar |
|----|---------|-----------|------|
| US-01 | Mahasiswa | mencatat mata kuliah, SKS, dan nilai per semester | IPS dan IPK terhitung otomatis |
| US-02 | Mahasiswa | melihat IPK, tren, dan total SKS di satu layar | tahu kondisi studi saya sekilas |
| US-03 | Mahasiswa | mengetahui batas SKS semester depan | tidak salah mengisi KRS |
| US-04 | Mahasiswa | memasukkan target IPK | tahu IPS minimal yang harus dicapai |
| US-05 | Mahasiswa | melihat grafik IPS tiap semester | melihat naik-turunnya prestasi |
| US-06 | Mahasiswa | menghapus data dengan aman | bisa membatalkan jika salah tekan |
| US-07 | Mahasiswa | memilih tema terang atau gelap | nyaman dipakai |

## 4. Kebutuhan Fungsional
| ID | Kebutuhan | Kriteria penerimaan | Prioritas |
|----|-----------|---------------------|-----------|
| FR-01 | CRUD semester | Tambah, ubah nama, hapus semester. Nama tidak kosong dan tidak duplikat (tak peka huruf besar/kecil). | Wajib |
| FR-02 | CRUD mata kuliah dalam semester | Tambah, ubah, hapus mata kuliah dengan nama, SKS bulat 1 sampai 6, nilai huruf dari daftar. | Wajib |
| FR-03 | IPS per semester | IPS = jumlah(SKS x bobot) / jumlah SKS, dibulatkan 2 desimal round half up. Semester tanpa SKS menghasilkan "tidak dihitung", bukan error. | Wajib |
| FR-04 | IPK kumulatif | Dihitung dari seluruh mata kuliah semua semester, bukan rata-rata IPS. | Wajib |
| FR-05 | Batas SKS semester depan | Berdasarkan IPS semester terakhir yang berisi mata kuliah: >= 3,00 maka 24; 2,50-2,99 maka 21; 2,00-2,49 maka 18; di bawah 2,00 maka 15. | Wajib |
| FR-06 | Simulasi target IPK | IPS minimal = (target x (SKS lama + SKS baru) - IPK lama x SKS lama) / SKS baru, dibulatkan ke atas 2 desimal. Hasil > 4,00 maka "tidak mungkin dalam satu semester". Hasil <= 0 maka "target sudah tercapai". Input target lewat angka dan slider, SKS baru lewat slider, default = batas SKS. | Wajib |
| FR-07 | Grafik IPS | Grafik garis IPS per semester (fl_chart) dengan animasi dan tooltip. | Wajib |
| FR-08 | Dashboard | Kartu IPK, indikator tren naik/turun/datar terhadap semester sebelumnya, total SKS, batas SKS semester depan, ringkasan semester. | Wajib |
| FR-09 | Validasi form | Nama tidak kosong, SKS bulat 1-6, nilai huruf wajib dipilih, target IPK 0,00-4,00 (koma atau titik), nama semester unik. Pesan error bahasa Indonesia. | Wajib |
| FR-10 | Hapus aman | Dialog konfirmasi sebelum hapus dan snackbar Undo yang memulihkan data. | Wajib |
| FR-11 | Tema | Pilihan Ikuti Sistem, Terang, Gelap, tersimpan di perangkat. | Bonus |
| FR-12 | Persistensi | Data semester dan mata kuliah tersimpan di SQLite dan tetap ada setelah aplikasi ditutup. Hapus semester ikut menghapus mata kuliahnya (cascade). | Wajib |
| FR-13 | Chip warna nilai huruf | Tiap nilai huruf tampil dengan chip berwarna. | Bonus |
| FR-14 | Layar Pengaturan menampilkan aturan | Tabel bobot nilai dan batas SKS ditampilkan dari konfigurasi aturan, bukan angka tertulis ulang. | Bonus |
| FR-15 | Predikat kelulusan (mis. Cumlaude) | Hanya jika aturannya ada di file konfigurasi. **Belum dibuat.** | Opsional |
| FR-16 | Login opsional (Google, Email, Tamu) | Pengguna dapat masuk dengan Google, Email/Password (masuk & daftar), atau memilih **Lanjut tanpa akun (Mode Tamu)** agar tetap bisa dipakai offline. Pesan error bahasa Indonesia jelas saat batal/tanpa internet/gagal. | Wajib |
| FR-17 | Data lokal terpisah per akun | Data semester & mata kuliah disimpan lokal di SQLite per `uid` (`targetin_<uid>.db`), sedangkan Mode Tamu memakai database bawaan (`kalkulator_ipk.db`). Tanpa sinkronisasi cloud. | Wajib |
| FR-18 | Bagian Akun di Pengaturan | Menampilkan profil dasar (foto/inisial, nama, email) dan tombol **Keluar** dengan dialog konfirmasi, atau status Mode Tamu dengan tombol **Masuk**. | Wajib |
| FR-19 | Identitas aplikasi Targetin | Nama tampil **Targetin**, `applicationId` `com.wirayudha.targetin`, ikon launcher & adaptive icon (termasuk monochrome Android 13+), serta logo pada layar Login dan Beranda. | Wajib |

## 5. Aturan Bisnis
Seluruh angka ada di `lib/services/grading_rules.dart`.

| Nilai | A | B+ | B | C+ | C | D | E |
|-------|---|----|---|----|---|---|---|
| Bobot | 4,0 | 3,5 | 3,0 | 2,5 | 2,0 | 1,0 | 0,0 |

- Pembulatan 2 desimal, round half up, dihitung dengan integer (SKS x bobot dalam puluhan).
- IPS maksimum 4,00. SKS per mata kuliah 1-6.
- Batas SKS: lihat FR-05. Bawaan jika IPS < 2,00 adalah 15 SKS.
- Simulasi memakai IPK lama yang sudah dibulatkan 2 desimal.

## 6. Kebutuhan Non-Fungsional
| ID | Kebutuhan |
|----|-----------|
| NFR-01 | Setiap layar punya tampilan kosong, memuat, dan error dengan tombol "Coba Lagi". |
| NFR-02 | Logika perhitungan adalah Dart murni (tanpa impor Flutter) dan terpisah dari tampilan. |
| NFR-03 | Semua angka aturan bisnis berada di satu file konfigurasi, tanpa angka ajaib di layar. |
| NFR-04 | `flutter analyze` bersih. |
| NFR-05 | Tes otomatis untuk logika, data, validator, dan provider. |
| NFR-06 | State management: Provider. Penyimpanan: sqflite dan shared_preferences. |
| NFR-07 | Platform target: Android. |

## 7. Daftar Layar
| ID | Layar | Tujuan | Navigasi |
|----|-------|--------|----------|
| SC-01 | Beranda (Dashboard) | Ringkasan IPK, tren, SKS | Tab bawah; ikon pengaturan ke SC-06; tombol ke SC-04 dan SC-05 |
| SC-02 | Daftar Semester | Tambah, ubah, hapus semester | Tab bawah; buka SC-03 |
| SC-03 | Detail Semester | Daftar mata kuliah, IPS, form tambah/ubah (bottom sheet) | Dari SC-02 |
| SC-04 | Simulasi Target | Hitung IPS minimal untuk target IPK | Tab bawah |
| SC-05 | Grafik IPS | Tren IPS per semester | Tab bawah |
| SC-06 | Pengaturan | Kelola akun/keluar, pilih tema, lihat aturan nilai dan batas SKS | Dari SC-01 |
| SC-07 | Login / Selamat Datang | Masuk dengan Google, Email/Password, atau Lanjut tanpa akun (Mode Tamu) | Gerbang awal saat belum ada sesi |

## 8. Alur Pengguna Utama
1. **Isi data:** SC-02, tambah semester, buka SC-03, tambah mata kuliah dengan nama, SKS, nilai. IPS muncul.
2. **Lihat hasil:** SC-01 menampilkan IPK, tren, total SKS, batas SKS.
3. **Simulasi:** SC-04, isi target dan SKS, baca IPS minimal.
4. **Grafik:** SC-05 setelah minimal dua semester berisi.
5. **Hapus dan batalkan:** hapus semester atau mata kuliah, konfirmasi, tekan Undo.
6. **Ganti tema:** SC-01, ikon pengaturan, pilih tema.

## 9. Model Data
**semesters:** `id` INTEGER PK AUTOINCREMENT, `name` TEXT NOT NULL UNIQUE, `order_index` INTEGER NOT NULL.
**courses:** `id` INTEGER PK AUTOINCREMENT, `semester_id` INTEGER NOT NULL FK ke semesters(id) ON DELETE CASCADE, `name` TEXT NOT NULL, `credits` INTEGER NOT NULL, `grade` TEXT NOT NULL.
Preferensi tema: kunci `app_theme_mode` di shared_preferences (`system`, `light`, `dark`).
Preferensi sesi tamu: kunci `auth_guest_mode` di shared_preferences (`bool`).
Pemisahan database lokal: `kalkulator_ipk.db` untuk Mode Tamu dan `targetin_<uid>.db` untuk akun terautentikasi.

## 10. Di Luar Cakupan
- Sinkronisasi cloud atau backup jarak jauh (data tetap lokal di perangkat).
- Ekspor transkrip (PDF/CSV).
- Aturan nilai yang bisa diubah pengguna di dalam aplikasi.
- Dukungan iOS, web, dan desktop.
- Predikat kelulusan (FR-15) pada versi ini.

## 11. Asumsi dan Pertanyaan Terbuka
- Target platform diasumsikan hanya Android. Folder iOS, web, dan desktop ada dari template, tetapi sqflite tidak diinisialisasi untuk platform itu.
- Dependensi `material_ui` dipakai di 13 file (semua layar, tema, dan widget). Alasannya tidak tertulis di spec atau rules. Perlu dikonfirmasi.
- Bahwa `flutter analyze` bersih dan 26 tes lulus tidak diverifikasi untuk dokumen ini (Flutter tidak tersedia).

## 12. Kriteria Selesai
- [ ] Semua FR Wajib berjalan di Android
- [ ] Data tetap ada setelah aplikasi ditutup
- [ ] `flutter analyze` bersih (dijalankan oleh pemilik)
- [ ] `flutter test` hijau (dijalankan oleh pemilik)
- [ ] README dengan screenshot yang benar-benar ada
- [ ] APK release dibuat dan dicoba
