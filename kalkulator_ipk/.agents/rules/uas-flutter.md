# Aturan proyek UAS: Kalkulator IPK dan Rencana Studi

## Teknologi
- Flutter stable terbaru, Dart 3. State management: Provider saja.
- Database lokal: sqflite. Grafik: fl_chart. Tema: Material 3.
- Jangan menambah dependensi baru tanpa bertanya dulu.

## Struktur folder
lib/models, lib/services, lib/screens, lib/widgets, lib/providers, lib/data

## Aturan bisnis
- Semua angka aturan (bobot nilai, tabel batas SKS, pembulatan, IPS maksimum)
  hanya ada di lib/services/grading_rules.dart.
- Perhitungan ada di lib/services/gpa_calculator.dart: Dart murni,
  tanpa import Flutter, tanpa angka ajaib.
- Hitung dengan integer, bulatkan round half up secara eksplisit.
- Jika total SKS = 0, jangan hitung IPS/IPK (hindari bagi nol).

## Kualitas
- Setiap perubahan logika wajib disertai unit test di folder test.
- Contoh uji dosen wajib ada: IPS 3,00 -> 24 SKS; IPS 2,49 -> 18 SKS;
  IPK 3,00 (60 SKS), target 3,20, 20 SKS -> IPS minimal 3,80.
- Jalankan `flutter analyze` dan `flutter test` sebelum menyatakan selesai.
- Setiap form harus punya validasi dan pesan error yang jelas.
- Setiap layar harus punya tampilan data kosong, memuat, dan error.

## Gaya kerja
- Beri komentar singkat bahasa Indonesia pada fungsi aturan bisnis.
- Jelaskan keputusan penting dalam 1-2 kalimat supaya mudah dipelajari.
- Jangan menulis kode yang tidak bisa dijelaskan secara sederhana. Beri komentar singkat bahasa Indonesia pada fungsi aturan bisnis.

Spesifikasi lengkap ada di docs/spec.md. Baca file itu di awal setiap tahap.