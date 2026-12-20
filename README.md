# <img src="kalkulator_ipk/assets/branding/targetin-logo-512.png" width="32" alt="Logo Targetin" /> Targetin — Kalkulator IPK dan Rencana Studi

Aplikasi mobile Flutter open source untuk membantu mahasiswa mencatat nilai mata kuliah per semester, menghitung Indeks Prestasi Semester (IPS) dan Indeks Prestasi Kumulatif (IPK), menentukan batas maksimum SKS semester berikutnya, memvisualisasikan tren IPS dalam grafik, serta mensimulasikan IPS minimal untuk mencapai target IPK.

Targetin dikembangkan sebagai proyek yang terbuka untuk dipelajari, digunakan, dan dikembangkan lebih lanjut oleh komunitas.

## Pengembang

- [I Putu Wirayudha Brahmananda](https://github.com/wirayudhabn) — pengembang utama dan maintainer

---

## Fitur Utama

1. **CRUD Data Semester dan Mata Kuliah** — Tambah, lihat, ubah, dan hapus semester serta mata kuliah (nama, jumlah SKS 1–6, dan nilai huruf), dilengkapi dialog konfirmasi hapus dan snackbar **Undo**.
2. **Perhitungan IPS & IPK Otomatis** — IPS dihitung per semester, sedangkan IPK kumulatif dihitung dari seluruh mata kuliah di semua semester menggunakan aritmetika integer dan pembulatan *round half up* 2 desimal.
3. **Penentuan Batas SKS Semester Depan** — Menghitung batas maksimum SKS secara otomatis berdasarkan IPS semester terakhir yang memiliki mata kuliah.
4. **Simulasi Target IPK** — Menghitung IPS minimal semester depan untuk mencapai target IPK (dengan input angka dan slider), dibulatkan ke atas (*ceil*) pada 2 desimal.
5. **Grafik Tren IPS (`fl_chart`)** — Menampilkan grafik garis tren IPS per semester dengan animasi halus dan tooltip interaktif.
6. **Persistensi Lokal & Pengaturan Tema** — Data semester dan mata kuliah disimpan di SQLite (`sqflite`) secara terpisah per akun (`targetin_<uid>.db`) atau mode tamu (`kalkulator_ipk.db`), sedangkan preferensi tema Material 3 (Sistem, Terang, Gelap) disimpan dengan `shared_preferences`.
7. **Login Opsional (Google, Email/Password, & Mode Tamu)** — Autentikasi melalui Firebase Auth (`firebase_auth` + `google_sign_in`) bersifat opsional; pengguna tetap dapat memilih **Lanjut tanpa akun (Mode Tamu)** secara offline. Tidak ada sinkronisasi cloud.

### Catatan Privasi
Aplikasi hanya membaca profil dasar akun (UID, nama tampilan, email, dan URL foto profil) untuk menampilkan identitas di Beranda/Pengaturan dan memisahkan database SQLite lokal per akun. Tidak ada token yang disimpan manual dan tidak ada data nilai yang dikirim ke server/cloud.

---

## Aturan Bisnis

Seluruh konstanta aturan bisnis disimpan terpusat di [`lib/services/grading_rules.dart`](kalkulator_ipk/lib/services/grading_rules.dart) dan dibaca oleh [`lib/services/gpa_calculator.dart`](kalkulator_ipk/lib/services/gpa_calculator.dart):

### 1. Bobot Nilai Huruf
| Nilai Huruf | Bobot |
| :---: | :---: |
| `A` | `4,0` |
| `B+` | `3,5` |
| `B` | `3,0` |
| `C+` | `2,5` |
| `C` | `2,0` |
| `D` | `1,0` |
| `E` | `0,0` |

### 2. Rumus IPS dan IPK
- $\text{IPS / IPK} = \frac{\sum (\text{SKS} \times \text{Bobot})}{\sum \text{SKS}}$, dibulatkan **2 angka di belakang koma** (*round half up*).
- IPK dihitung dari **seluruh mata kuliah di semua semester**, bukan rata-rata IPS tiap semester.
- Jika total SKS = `0`, IPS/IPK tidak dihitung (`null`) untuk menghindari pembagian dengan nol.

### 3. Batas SKS Semester Berikutnya
Ditentukan dari IPS semester terakhir yang sudah dibulatkan 2 desimal:
- `IPS >= 3,00` → **24 SKS**
- `2,50` s.d. `2,99` → **21 SKS**
- `2,00` s.d. `2,49` → **18 SKS**
- `< 2,00` → **15 SKS**

### 4. Simulasi Target IPK
$$\text{IPS Minimal} = \frac{\text{Target IPK} \times (\text{SKS}_{\text{lama}} + \text{SKS}_{\text{baru}}) - \text{IPK}_{\text{lama}} \times \text{SKS}_{\text{lama}}}{\text{SKS}_{\text{baru}}}$$

- Hasil dibulatkan **ke atas (*ceil*) pada 2 desimal** agar IPS yang disarankan benar-benar cukup mencapai target.
- Jika hasil `> 4,00`, aplikasi menampilkan bahwa **target tidak mungkin dicapai dalam satu semester**.
- Jika hasil `<= 0,00`, aplikasi menampilkan bahwa **target sudah tercapai**.

---

## Struktur Folder

```text
kalkulator_ipk/lib/
├── data/        # DatabaseHelper (sqflite) & StudyRepository
├── models/      # Model Semester & Course (toMap, fromMap, copyWith)
├── providers/   # StudyProvider & ThemeProvider (Provider / ChangeNotifier)
├── screens/     # Dashboard, Daftar Semester, Detail Semester, Simulasi, Grafik, Pengaturan
├── services/    # GradingRules, GpaCalculator, InputValidator (Dart murni)
├── theme/       # Konfigurasi Material 3 light/dark theme & warna chip nilai
├── utils/       # Formatter angka koma Indonesia (formatGpa, formatTrend)
└── widgets/     # GradeChip, ConfirmDeleteDialog, StateViews (Loading/Empty/Error)
```

---

## Cara Menjalankan Aplikasi

Aplikasi ini menargetkan platform **Android** saja (emulator atau perangkat Android fisik; folder `ios`, `web`, dan desktop dari template bawaan tidak didukung). Pastikan Flutter SDK (stable terbaru, Dart 3) sudah terpasang dan emulator atau perangkat Android terhubung.

### Catatan Setup Firebase (untuk Login Google & Email)
File `android/app/google-services.json` **tidak disertakan di repositori publik** demi keamanan. Untuk mengaktifkan login Google/Email di perangkat Anda:
1. Buat proyek di Firebase Console, tambahkan aplikasi Android dengan `applicationId` `com.wirayudha.targetin`.
2. Daftarkan SHA-1 debug perangkat Anda dan aktifkan provider **Google** serta **Email/Password** di menu **Authentication**.
   Untuk APK release, daftar juga SHA-1 keystore release dengan:

   ```bash
   keytool -list -v -keystore android/app/release-keystore.jks -alias targetin-release
   ```

   Setelah menambahkan SHA-1 release, unduh ulang `google-services.json` agar OAuth client release tercatat.
3. Unduh `google-services.json` ke `kalkulator_ipk/android/app/google-services.json`.

```bash
cd kalkulator_ipk
flutter pub get
flutter run
```

Untuk memeriksa kualitas kode statis:

```bash
flutter analyze
```

---

## Cara Menjalankan Unit & Widget Test

Proyek ini memiliki 26 pengujian di folder `test/` (`gpa_calculator_test.dart`, `study_data_and_provider_test.dart`, dan `widget_test.dart`) yang mencakup 3 contoh uji wajib dosen, kasus tepi pembulatan & batas SKS, CRUD `sqflite` in-memory, validasi form, `StudyProvider`, dan widget test awal.

```bash
cd kalkulator_ipk
flutter test
```

---

## Build APK Release

Untuk membangun file APK versi rilis Android:

1. Buat keystore release sendiri dan jangan commit keystore atau password:

```bash
keytool -genkeypair -v -keystore android/app/release-keystore.jks -storetype JKS -alias targetin-release -keyalg RSA -keysize 2048 -validity 10000
```

2. Buat `android/key.properties` (file ini diabaikan Git):

```properties
storePassword=<password-keystore>
keyPassword=<password-key>
keyAlias=targetin-release
storeFile=app/release-keystore.jks
```

3. Bangun APK:

```bash
cd kalkulator_ipk
flutter build apk --release
```

Setelah proses build selesai, file APK hasil kompilasi berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Jika ingin membuat APK terpisah per arsitektur CPU (ukuran file lebih kecil):

```bash
flutter build apk --release --split-per-abi
```

Output split APK berada di folder `build/app/outputs/flutter-apk/` (`app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk`, dan `app-x86_64-release.apk`).

---

## Contoh Data Dummy untuk Isi Sekaligus

Jika ingin mencoba aplikasi dengan data riwayat studi lengkap, buka **Pengaturan → Impor / Ekspor Data (CSV) → Impor Banyak Data dengan Tempel**, lalu salin seluruh isi CSV berikut dan tempel ke kotak data.

```csv
Semester,Mata Kuliah,SKS,Nilai
Semester 1,Organisasi dan Arsitektur Komputer,3,B
Semester 1,Agama,2,A
Semester 1,Pancasila,2,B+
Semester 1,Analisis dan Desain Sistem,3,A
Semester 1,Dasar-dasar Pemrograman,4,C+
Semester 1,Kalkulus,3,C
Semester 1,Bahasa Inggris,2,A
Semester 2,Kewarganegaraan,2,A
Semester 2,Sistem Operasi,2,C+
Semester 2,Human-Computer Interaction,3,A
Semester 2,Matematika Diskrit,3,C
Semester 2,Struktur Data dan Algoritma,4,B
Semester 2,Bahasa Indonesia,2,A
Semester 2,Basis Data,4,B+
Semester 3,Kecerdasan Buatan,3,C+
Semester 3,Jaringan Komputer,4,A
Semester 3,Bahasa Inggris Profesi,2,A
Semester 3,Pemrograman Berorientasi Objek,4,A
Semester 3,Logika Matematika,3,C+
Semester 3,Rekayasa Perangkat Lunak,3,B+
Semester 4,Desain dan Analisis Algoritma,3,C+
Semester 4,Aljabar Linier,3,C+
Semester 4,Basis Data Lanjutan,3,A
Semester 4,Bisnis dan Digitalisasi UMKM,3,A
Semester 4,Keamanan Data dan Informasi,3,B
Semester 4,Manajemen Proyek Teknologi Informasi,3,A
Semester 4,Pemrograman Web,4,A
Semester 5,Pemrograman Web Lanjutan,4,B
Semester 5,Pemrograman Mobile,4,A
Semester 5,Machine Learning,3,C+
Semester 5,Sistem Terdistribusi,3,B+
Semester 5,Komputasi Awan,3,B
Semester 5,Metodologi Penelitian,2,A
Semester 5,Pengujian Perangkat Lunak,3,C+
Semester 6,Technopreneur,3,A
Semester 6,Data Mining,3,B
Semester 6,Keamanan Jaringan,3,C
Semester 6,Pengolahan Citra Digital,3,B+
Semester 6,Etika Profesi,2,A
Semester 6,Business Intelligence,3,A
Semester 6,Internet of Things,3,C+
Semester 7,Kerja Praktik,4,A
Semester 7,Deep Learning,3,C+
Semester 7,Blockchain,3,A
Semester 7,Seminar Proposal,2,B+
Semester 7,Manajemen Layanan TI,3,C+
Semester 7,Etika dan Hukum Siber,3,A
Semester 8,Skripsi,6,A
Semester 8,Kuliah Kerja Nyata,3,A
Semester 8,Tata Kelola TI,3,B
Semester 8,Kewirausahaan Digital,2,B+
```

Semester yang belum ada akan dibuat otomatis. Data ini akan ditambahkan ke data yang sudah ada, bukan menggantinya.

---

## Screenshot Aplikasi

> **Catatan:** Ambil screenshot dari emulator/perangkat lalu simpan ke folder `kalkulator_ipk/docs/screenshots/` dan perbarui tautan gambar di bawah ini.

| 1. Beranda (Dashboard) | 2. Daftar & Detail Semester |
| :---: | :---: |
| ![Dashboard](kalkulator_ipk/docs/screenshots/01-dashboard.jpeg) | ![Semester](kalkulator_ipk/docs/screenshots/02-semester-detail.jpeg) |
| *Placeholder: `kalkulator_ipk/docs/screenshots/01-dashboard.png`* | *Placeholder: `kalkulator_ipk/docs/screenshots/02-semester-detail.png`* |

| 3. Simulasi Target IPK | 4. Grafik Tren IPS |
| :---: | :---: |
| ![Simulasi Target](kalkulator_ipk/docs/screenshots/03-simulasi-target.jpeg) | ![Grafik IPS](kalkulator_ipk/docs/screenshots/04-grafik-ips.jpeg) |
| *Placeholder: `kalkulator_ipk/docs/screenshots/03-simulasi-target.png`* | *Placeholder: `kalkulator_ipk/docs/screenshots/04-grafik-ips.png`* |

*(Opsional)* Screenshot tambahan yang perlu diambil:
- `kalkulator_ipk/docs/screenshots/05-pengaturan-dark-mode.jpeg`
- `kalkulator_ipk/docs/screenshots/06-login.jpeg`

---

## Dokumen Pendukung

- Naskah Demo Video (3–5 menit): [`docs/demo-script.md`](kalkulator_ipk/docs/demo-script.md)
- 10 Pertanyaan Dosen & Jawaban Singkat: [`docs/qa-dosen.md`](kalkulator_ipk/docs/qa-dosen.md)
- Spesifikasi Proyek: [`docs/spec.md`](kalkulator_ipk/docs/spec.md)
- Design System: [`docs/design-system.md`](kalkulator_ipk/docs/design-system.md)
