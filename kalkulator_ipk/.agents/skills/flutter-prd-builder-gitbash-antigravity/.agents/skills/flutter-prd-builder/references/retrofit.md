# Mode LANJUTAN: PRD untuk kode yang sudah ada

Tujuan: menambah PRD dan memperbaiki selisihnya TANPA mengulang dari awal.

## R1. Inventaris (baca saja, jangan ubah apa pun)
```bash
find lib -name '*.dart'
cat pubspec.yaml
find test -name '*.dart'
grep -nE "^[[:space:]]*(test|testWidgets|group)\(" test/*.dart
ls docs
```
Catat: fitur yang terlihat dari layar, model data dari database helper, aturan bisnis dari file konfigurasi, dan paket di luar stack bawaan.

## R2. PRD terbalik + analisis selisih
1. Tulis `docs/PRD.md` dari apa yang benar-benar ada di kode dan dari `docs/spec.md` bila ada. Jangan mengarang fitur. Hal yang tidak pasti masuk "Asumsi dan Pertanyaan Terbuka".
2. Tulis `docs/GAP.md`:

| ID | Kebutuhan PRD | Kondisi di kode | Status | Tindakan |
|----|---------------|-----------------|--------|----------|
| FR-01 | ... | file:baris | Sesuai / Sebagian / Belum / Menyimpang | ... |

3. Cari pelanggaran aturan emas secara aktif:
```bash
# angka ajaib di layar (sesuaikan angka dengan aturan proyek)
grep -nE "(max|min|divisions):[[:space:]]*[0-9]+" lib/screens/*.dart lib/widgets/*.dart
# paket di luar stack
grep -nE "^  [a-z_]+:" pubspec.yaml
# tautan gambar README, lalu cek apakah filenya ada
grep -n '!\[' README.md ; ls docs/screenshots
```
4. **GERBANG**: tampilkan `GAP.md` ringkas, minta user memilih item yang diperbaiki. Berhenti.

## R3. Perbaiki per item
Untuk tiap item yang disetujui:
1. Tambah atau perbarui tes yang gagal lebih dulu bila item menyangkut aturan.
2. Ubah kode seminimal mungkin. Jangan menyentuh file lain.
3. `flutter analyze` dan `flutter test`.
4. Perbarui baris di `GAP.md` dan `STATUS.md`. Satu commit per item: `fix(<ID>): <ringkasan>`.

## R4. Kapan boleh mulai ulang
Hanya jika user sendiri memutuskan mengganti stack atau arsitektur besar. Jika ya, jelaskan dampaknya dulu dan minta konfirmasi tertulis. Perubahan PRD yang hanya menambah atau mengubah fitur BUKAN alasan mengulang: tambahkan ID baru, tulis tesnya, dan implementasikan.
