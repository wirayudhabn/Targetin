# Template PRD

Salin ke `docs\PRD.md`. Hapus bagian yang tidak relevan, jangan menambah bagian kosong.

```markdown
# PRD: <Nama Aplikasi>
Versi: 1.0 | Tanggal: <tanggal> | Pemilik: <nama, NIM> | Status: Draft / Disetujui

## 1. Ringkasan
1-2 kalimat: apa aplikasinya dan masalah yang diselesaikan.

## 2. Target Pengguna
Siapa pengguna utama dan konteks pemakaiannya.

## 3. User Stories
| ID | Sebagai | Saya ingin | Agar |
|----|---------|-----------|------|
| US-01 | ... | ... | ... |

## 4. Kebutuhan Fungsional
| ID | Kebutuhan | Kriteria penerimaan (bisa diuji) | Prioritas |
|----|-----------|----------------------------------|-----------|
| FR-01 | ... | Diberikan ..., ketika ..., maka ... | Wajib |

## 5. Aturan Bisnis
Tabel atau daftar aturan persis (angka, rumus, pembulatan, batas). Ini yang masuk file konfigurasi.

## 6. Kebutuhan Non-Fungsional
| ID | Kebutuhan |
|----|-----------|
| NFR-01 | Data tetap ada setelah aplikasi ditutup |
| NFR-02 | Setiap layar punya state kosong, memuat, error |
| NFR-03 | `flutter analyze` bersih |

## 7. Daftar Layar
| ID | Layar | Tujuan | Komponen utama | Navigasi ke |
|----|-------|--------|----------------|-------------|
| SC-01 | ... | ... | ... | ... |

## 8. Alur Pengguna Utama
Langkah bernomor untuk tiap alur penting (dipakai sebagai skenario uji manual).

## 9. Model Data
Tabel, kolom, tipe, relasi, aturan hapus (misal cascade).

## 10. Di Luar Cakupan (Non-Goals)
Hal yang sengaja tidak dibuat.

## 11. Asumsi dan Pertanyaan Terbuka
Asumsi yang dibuat agen, ditandai agar user bisa mengoreksi.

## 12. Kriteria Selesai
Daftar centang final (fitur wajib berjalan, data persisten, analyze bersih, tes hijau, README, APK).
```
