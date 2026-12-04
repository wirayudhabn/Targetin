Dokumen ini adalah spesifikasi lengkap proyek. Jangan mengerjakan semuanya
sekaligus. Kerjakan HANYA tahap yang diminta lewat workflow, lalu berhenti.

Proyek Flutter sudah dibuat dengan `flutter create` di folder ini. Jangan buat
proyek baru, kerjakan di dalam proyek yang ada. Gunakan skill ui-ux-pro-max
(stack Flutter, Material 3) saat merancang tampilan.

PERAN
Kamu adalah senior Flutter engineer. Bangun aplikasi Flutter lengkap bernama
"Kalkulator IPK dan Rencana Studi" untuk UAS Pemrograman Mobile (IF23P1903).
Pemilik: I Putu Wirayudha Brahmananda, NIM 2401020059. Dikerjakan individu.
Kode harus mudah dijelaskan, karena dosen akan bertanya tentang kode dan
meminta pengubahan satu aturan kecil saat demo lalu menjalankan ulang unit test.

DESKRIPSI APLIKASI
Aplikasi untuk mahasiswa mencatat nilai mata kuliah per semester, menghitung IPS
dan IPK, menentukan batas SKS semester berikutnya, dan mensimulasikan IPS minimal
yang dibutuhkan untuk mencapai IPK target.

FITUR WAJIB (semua harus berjalan)
1. CRUD data semester dan mata kuliah (nama, SKS, nilai huruf).
2. Perhitungan IPS per semester dan IPK kumulatif.
3. Batas SKS semester berikutnya berdasarkan IPS semester terakhir.
4. Simulasi target: IPS minimal semester depan agar IPK mencapai target.
5. Grafik IPS per semester (fl_chart).

ATURAN BISNIS (tepat seperti ini)
- Bobot: A=4,0; B+=3,5; B=3,0; C+=2,5; C=2,0; D=1,0; E=0.
- IPS dan IPK = jumlah(SKS x bobot) / jumlah SKS, dibulatkan 2 angka di belakang
  koma. IPK dihitung dari seluruh mata kuliah semua semester (bukan rata-rata IPS).
- Batas SKS (berdasarkan IPS yang sudah dibulatkan 2 desimal):
  IPS >= 3,00 -> 24 SKS; 2,50 s.d. 2,99 -> 21 SKS; 2,00 s.d. 2,49 -> 18 SKS;
  < 2,00 -> 15 SKS.
- Simulasi target: IPS minimal = (target x (SKS_lama + SKS_baru) - IPK_lama x SKS_lama)
  / SKS_baru. Jika hasil > 4,00, tampilkan bahwa target tidak mungkin dicapai dalam
  satu semester. Jika hasil <= 0, tampilkan bahwa target sudah tercapai. Pembulatan
  hasil simulasi ke atas pada 2 desimal agar IPS yang disarankan benar-benar cukup.
- Jika belum ada data (SKS = 0), IPS/IPK tidak dihitung (jangan bagi nol).

CONTOH UJI WAJIB MASUK UNIT TEST
- A (3 SKS), B (2 SKS), C (3 SKS): IPS 3,00, batas SKS 24.
- IPS 2,49: batas SKS 18.
- IPK 3,00 dari 60 SKS, target 3,20, 20 SKS semester depan: IPS minimal 3,80.
Tambahkan juga kasus tepi (minimal total 12 test): batas tepat 3,00 / 2,50 / 2,00,
IPS 2,99 dan 1,99, target > 4,00, target sudah tercapai, semester kosong, semua
nilai E, pembulatan 2 desimal (misalnya hasil x,xx5), IPK lintas beberapa semester.

SYARAT TEKNIS (wajib semua)
1. Flutter stable terbaru, Dart 3.
2. Minimal 4 layar dengan navigasi (go_router atau Navigator), contoh:
   Beranda/Dashboard, Daftar Semester, Detail Semester + form mata kuliah,
   Simulasi Target, Grafik.
3. Model dengan fromMap dan toMap: Semester, Course (Mata Kuliah).
4. Data tersimpan di perangkat dan tetap ada setelah aplikasi ditutup (sqflite;
   gunakan sqflite_common_ffi hanya jika perlu untuk desktop/test).
5. CRUD penuh untuk semester dan mata kuliah.
6. Setiap form punya validasi dan pesan error jelas (nama tidak kosong, SKS bilangan
   bulat 1-6, nilai huruf wajib dipilih dari daftar, target IPK 0,00-4,00, nama
   semester tidak duplikat).
7. State management: Provider (atau Riverpod/Bloc, pilih satu dan konsisten).
8. Pisahkan logika dari tampilan. Struktur folder:
   lib/models, lib/services (atau logic), lib/screens, lib/widgets, lib/providers,
   lib/data (repository/database).
9. Aturan bisnis ditulis sebagai fungsi/kelas Dart murni tanpa widget dan tanpa
   dependensi Flutter, mis. lib/services/gpa_calculator.dart, diuji minimal 5 unit
   test di folder test (target saya 12+).
10. Tampilan untuk data kosong (empty state dengan ajakan menambah data), sedang
    memuat (loading indicator), dan error (pesan + tombol coba lagi).
11. `flutter analyze` harus bersih tanpa error (usahakan tanpa warning juga).

DESAIN UNTUK DEMO (penting)
Dosen akan meminta saya mengubah satu aturan saat itu juga. Maka:
- Taruh semua angka aturan di SATU file konfigurasi (mis.
  lib/services/grading_rules.dart): peta bobot nilai, tabel batas SKS (list ambang
  batas -> SKS), jumlah desimal pembulatan, nilai maksimum IPS (4,00).
- Fungsi perhitungan membaca dari konfigurasi itu, tanpa angka ajaib di tempat lain.
- Hindari kesalahan floating point: hitung dengan integer (mis. SKS x bobot dalam
  puluhan) lalu bulatkan dengan round half up secara eksplisit, dan beri komentar
  yang menjelaskan alasannya.
- Beri komentar singkat berbahasa Indonesia di fungsi aturan bisnis agar mudah
  dijelaskan.

TAMPILAN DAN KEUNIKAN (agar menonjol, tetap rapi dan tidak berlebihan)
- Material 3, mode gelap (bonus, sekaligus bisa dipilih manual di Pengaturan, tersimpan
  di perangkat).
- Dashboard: kartu IPK besar, indikator tren naik/turun dibanding semester
  sebelumnya, total SKS, dan batas SKS semester depan.
- Predikat kelulusan berdasarkan IPK (mis. Cumlaude) hanya jika bisa dibuat sebagai
  aturan yang ada di file konfigurasi, dan tidak boleh mengubah aturan wajib.
- Simulasi target: tampilkan hasil dengan bahasa yang jelas ("Kamu butuh IPS minimal
  3,80 di semester depan" atau "Target tidak mungkin dicapai dalam satu semester"),
  plus slider/input untuk target dan SKS semester depan (default = batas SKS).
- Chip warna untuk tiap nilai huruf dan animasi halus pada grafik.
- Konfirmasi sebelum menghapus, snackbar dengan aksi Undo.
- Fitur bonus lain hanya jika semua fitur wajib sudah selesai dan stabil
  (maksimal tambahan nilai 5 poin, jadi jangan korbankan kualitas fitur wajib).

CARA KERJA
1. Mulai dengan rencana singkat (struktur folder, skema database, daftar layar).
2. Tulis dulu logika murni + unit test, jalankan `flutter test` sampai hijau.
3. Lanjut ke database/repository, provider, lalu layar satu per satu.
4. Jalankan `flutter analyze` dan `flutter test` setelah tiap tahap besar.
5. Jangan menambah dependensi yang tidak perlu. Dependensi yang diharapkan:
   provider, go_router (opsional), sqflite, path, fl_chart, shared_preferences
   (untuk tema saja).
6. Jelaskan setiap keputusan penting dalam 1-2 kalimat supaya saya paham kodenya.

YANG HARUS DIHASILKAN
- Kode proyek lengkap yang bisa dijalankan (`flutter run`).
- README.md: nama, NIM, judul aplikasi, deskripsi singkat, cara menjalankan, daftar
  aturan bisnis, cara menjalankan test, dan placeholder untuk minimal 4 screenshot.
- Petunjuk build APK release (`flutter build apk --release`).
- Naskah demo video 3-5 menit yang memperlihatkan semua fitur wajib dalam urutan
  yang rapi.
- Daftar jawaban singkat untuk pertanyaan dosen yang mungkin muncul (mis. "di mana
  aturan batas SKS?", "bagaimana mengubah batas SKS 24 jadi 22?", "kenapa pakai
  Provider?").

KRITERIA SELESAI
Semua fitur wajib berjalan, data persisten, `flutter analyze` bersih,
`flutter test` hijau (termasuk 3 contoh uji dari dosen), tampilan empty/loading/error
ada, struktur folder sesuai, dan perubahan satu aturan cukup dilakukan di satu file.