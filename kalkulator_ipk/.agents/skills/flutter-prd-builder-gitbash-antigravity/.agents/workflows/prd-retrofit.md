---
description: Buat PRD dari kode yang sudah ada, cek selisihnya, lalu perbaiki per item tanpa mengulang
---

1. Baca skill `flutter-prd-builder` (SKILL.md dan references/retrofit.md) dan
   `.agents/rules/uas-flutter.md`. Jalankan Tahap 0 untuk cek lingkungan Windows dan deteksi shell (Git Bash atau PowerShell).
2. Lakukan R1 (inventaris, hanya baca). Jangan mengubah file apa pun.
3. Lakukan R2: tulis docs/PRD.md dari kode yang ada dan docs/GAP.md.
4. Tampilkan ringkasan GAP.md (maksimal 15 baris) dan tanyakan item mana yang
   mau diperbaiki. Berhenti di sini sampai user memilih.
5. Untuk tiap item terpilih lakukan R3, satu per satu, dengan output nyata
   `flutter analyze` dan `flutter test` di akhir tiap item.
6. Akhiri dengan memperbarui docs/STATUS.md dan menampilkan item yang tersisa.
