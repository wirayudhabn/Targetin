---
name: flutter-prd-builder
description: Bangun atau lanjutkan aplikasi Flutter secara terstruktur dengan PRD sebagai sumber kebenaran, khusus Windows + Git Bash + Antigravity + Android. Pakai skill ini setiap kali user minta membuat aplikasi Flutter, menulis atau memperbarui PRD, membuat PRD dari kode yang sudah ada, mengecek kesesuaian kode dengan PRD (gap analysis), memperbaiki aplikasi Flutter bertahap, atau menyiapkan APK, README, dan demo untuk tugas kuliah. Gunakan juga saat user menyebut PRD, spesifikasi, tahapan pengembangan, UAS Flutter, atau "lanjutkan aplikasi saya", walau tidak menyebut nama skill ini.
---

# Flutter PRD Builder (Windows + Git Bash + Antigravity)

Pipeline kerja untuk aplikasi Flutter yang PRD-nya jadi sumber kebenaran, dan setiap fitur bisa ditelusuri ke kode serta tes. Dirancang untuk mahasiswa: kode harus bisa dijelaskan sendiri saat demo.

## Lingkungan (terkunci)
- OS: Windows 10/11. Shell bawaan: **Git Bash** (sintaks bash, path dengan slash biasa `lib/services/...`). Tidak ada Mac, Xcode, iOS Simulator, atau pm2.
- Editor/agen: Antigravity. Skill ini ada di `.agents/skills/flutter-prd-builder/`.
- Target uji: Android (emulator atau HP fisik). Jangan menjanjikan build atau tes iOS.
- **Deteksi shell sebelum menjalankan perintah.** Terminal agen Antigravity belum tentu Git Bash. Jalankan `echo "$BASH_VERSION"`: jika ada isinya, pakai perintah di bawah. Jika error atau kosong (PowerShell/cmd), pakai padanannya di `references/shell-cheatsheet.md`. Jangan mencampur sintaks dua shell dalam satu perintah.

### Jebakan Git Bash di Windows
- Program interaktif bisa menggantung. Awali dengan `winpty`, misalnya `winpty flutter doctor --android-licenses`.
- Git Bash mengubah argumen berawalan `/` menjadi path Windows. Untuk `adb shell ...` atau path Android, awali dengan `MSYS_NO_PATHCONV=1`.
- Akhir baris CRLF vs LF: tambahkan `.gitattributes` berisi `* text=auto` bila `git diff` menampilkan seluruh file berubah.
- `chmod` tidak berefek di Windows. Jangan mengandalkan izin eksekusi.
- `zip`/`unzip` tidak selalu ada di Git Bash. Jangan dijadikan langkah wajib.

## Stack bawaan (jangan diganti)
Flutter stable (Dart 3), Provider, sqflite (+ `sqflite_common_ffi` hanya untuk tes), shared_preferences, fl_chart bila ada grafik.
- JANGAN menambah dependensi baru (Riverpod, Supabase, go_router, dll.) tanpa bertanya dan mendapat persetujuan eksplisit. Alasan: user harus bisa menjelaskan tiap paket ke dosen.
- Jika `pubspec.yaml` sudah punya paket di luar daftar ini, laporkan di awal dan tanyakan alasannya. Jangan menghapusnya diam-diam.

## Aturan emas
1. **PRD dulu, kode kemudian.** Setiap kebutuhan di PRD punya ID (`FR-01`, `NFR-01`). Kode dan tes merujuk ID itu di komentar atau nama tes.
2. **Satu tahap per giliran.** Selesaikan satu tahap, tampilkan ringkasan, lalu BERHENTI menunggu persetujuan. Jangan lanjut sendiri.
3. **Jangan tulis ulang yang sudah benar.** File yang lulus tes dan sesuai PRD tidak disentuh.
4. **Satu sumber aturan bisnis.** Semua angka aturan di satu file konfigurasi, tanpa angka ajaib di layar atau widget.
5. **Bisa dijelaskan.** Tiap keputusan penting diberi 1-2 kalimat penjelasan. Komentar singkat berbahasa Indonesia pada fungsi aturan bisnis.
6. **Bukti, bukan klaim.** Jangan menulis "sudah lulus" sebelum `flutter analyze` dan `flutter test` benar-benar dijalankan dan outputnya dilaporkan.
7. **Rahasia** (kunci API dan sejenisnya) hanya di file yang masuk `.gitignore`. Jangan tampilkan di chat atau log.

## Pilih mode dulu
Periksa folder proyek:
```bash
[ -f docs/PRD.md ] && echo "PRD: ada" || echo "PRD: tidak ada"
[ -d lib ] && find lib -name '*.dart' | wc -l
```
- Tidak ada `lib/` berisi kode: **Mode BARU** (mulai dari Tahap 1).
- Ada kode tetapi tidak ada `docs/PRD.md`, atau PRD sudah ada tapi kode berubah: **Mode LANJUTAN** (baca `references/retrofit.md`, JANGAN mulai ulang).
- Ada keduanya: **Mode PERIKSA**. Lakukan Tahap R2 (gap analysis) saja, lalu laporkan.

Jangan pernah membuat proyek Flutter baru di atas proyek yang sudah ada.

## Tahap 0: Cek lingkungan Windows
Jalankan dan laporkan hasilnya. Jika ada yang gagal, beri perintah perbaikan lalu berhenti.
```bash
flutter doctor -v
which flutter adb git ; java -version
echo "$ANDROID_HOME" ; ls "$LOCALAPPDATA/Android/Sdk"
adb devices
```
Masalah umum di Windows:
- **Plugin gagal "symlink"**: aktifkan Developer Mode (`cmd.exe //c start ms-settings:developers`), lalu ulangi `flutter pub get`.
- **Path terlalu panjang / Gradle aneh**: pindahkan proyek ke path pendek, misalnya `C:/dev/<proyek>`, jangan di dalam OneDrive atau Desktop yang disinkronkan.
- **Lisensi Android**: `winpty flutter doctor --android-licenses`. Jangan menerima lisensi atas nama user tanpa izin.
- **`JAVA_HOME` salah**: pakai JDK yang dibawa Android Studio, cek lewat `flutter doctor -v`.
- **Antivirus memperlambat build Gradle pertama** (3-10 menit): normal, jalankan sekali dan tunggu.
- **Emulator lambat atau gagal**: pastikan virtualisasi (Hyper-V / WHPX) aktif, atau pakai HP fisik dengan USB debugging.

## Tahap 1: PRD (Mode BARU)
1. Dari prompt user, simpulkan: nama app, target pengguna, masalah, 3-6 fitur inti, data yang disimpan, dan apakah perlu login. Tanya maksimal 4 hal yang benar-benar tidak bisa disimpulkan; sisanya jadi asumsi tertulis.
2. Tulis `docs/PRD.md` memakai `references/prd-template.md`.
3. Tulis `docs/STATUS.md` berisi tabel jejak: `ID | Kebutuhan | File kode | Tes | Status`.
4. **GERBANG 1**: ringkas PRD (maks 10 baris), lalu tunggu persetujuan. Revisi bila diminta.

## Tahap 2: Logika murni + tes
- Aturan bisnis sebagai Dart murni (tanpa impor Flutter) di `lib/services/`, konstanta di satu file konfigurasi.
- Hitung dengan integer dan pembulatan eksplisit bila ada angka desimal sensitif. Jelaskan alasannya di komentar.
- Tes untuk setiap `FR` yang berupa aturan, termasuk kasus tepi (kosong, nol, batas tepat, maksimum).
- Jalankan `flutter test` dan `flutter analyze`; lanjut hanya jika bersih. **GERBANG 2.**

## Tahap 3: Data (database, repository, provider)
- Skema sesuai bagian Model Data di PRD. Aktifkan foreign key bila memakai relasi.
- Repository terpisah dari provider. Provider mengelola state loading, error, dan kosong.
- Validasi input di satu kelas validator, pesan error bahasa Indonesia yang jelas.
- Tes data memakai database in-memory (`sqflite_common_ffi`). **GERBANG 3.**

## Tahap 4: UI
- Satu layar per langkah, urut sesuai Daftar Layar di PRD. Tiap layar wajib punya tampilan kosong, memuat, dan error (dengan tombol coba lagi).
- Aksi hapus: dialog konfirmasi + Undo.
- Jangan menaruh angka aturan di layar. Ambil dari file konfigurasi.
- Setelah tiap layar: `flutter analyze`. **GERBANG 4** setelah semua layar.

## Tahap 5: Verifikasi di Android
```bash
flutter analyze
flutter test
flutter devices
flutter run -d <id-perangkat>
```
- Uji tiap Alur Utama di PRD secara manual, catat lulus/gagal per alur di `docs/STATUS.md`.
- Tes integrasi otomatis (`integration_test`) bersifat opsional dan butuh dependensi dev baru: tanya user dulu.
- Screenshot diambil user dari emulator atau HP dan disimpan di `docs/screenshots/`. Agen tidak boleh menulis tautan gambar ke README sebelum filenya ada.

## Tahap 6: Final
- `README.md`: identitas, deskripsi, cara menjalankan, aturan bisnis, cara menjalankan tes, screenshot.
- Build APK:
```bash
flutter build apk --release
mkdir -p dist
cp build/app/outputs/flutter-apk/app-release.apk dist/
```
  APK ini ditandatangani debug key: cukup untuk dipasang manual, bukan untuk Play Store. Jangan membuat keystore tanpa izin user.
- Ganti `description` di `pubspec.yaml` dan label app di `android/app/src/main/AndroidManifest.xml` dari nilai bawaan template.
- Naskah demo dan daftar tanya-jawab dosen bila diminta.

## Cara melapor di tiap gerbang
Tulis singkat: (1) apa yang dikerjakan, (2) output nyata `flutter analyze`/`flutter test`, (3) ID PRD yang tercakup, (4) satu pertanyaan atau keputusan untuk user. Lalu berhenti.

## Catatan Antigravity
- Skill dimuat berdasarkan `description`. Biarkan deskripsi tetap spesifik agar tidak terpicu untuk tugas yang tidak terkait.
- Perintah terminal di Antigravity bisa dijalankan dengan persetujuan user sesuai kebijakan terminal yang dipilih. Jangan menjalankan perintah destruktif (`rm -rf`, `Remove-Item -Recurse`, `git reset --hard`, `flutter clean` pada proyek orang lain) tanpa izin.
- Workflow `/prd-retrofit` (jika terpasang) menjalankan Mode LANJUTAN langkah demi langkah.
