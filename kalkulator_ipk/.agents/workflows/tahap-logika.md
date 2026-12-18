---
description: Tahap 1, bangun logika murni dan unit test sampai hijau
---

1. Baca .agents/rules/uas-flutter.md dan pastikan proyek Flutter sudah dibuat
   (jika belum, jalankan `flutter create` dengan nama paket kalkulator_ipk).
2. Buat lib/services/grading_rules.dart berisi bobot nilai, tabel batas SKS,
   jumlah desimal, dan IPS maksimum.
3. Buat lib/models/course.dart dan lib/models/semester.dart dengan fromMap dan toMap.
4. Buat lib/services/gpa_calculator.dart: hitung IPS, hitung IPK lintas semester,
   tentukan batas SKS, dan simulasi IPS minimal untuk target IPK.
5. Buat test/gpa_calculator_test.dart minimal 12 test: 3 contoh dosen,
   batas tepat 3,00/2,50/2,00, IPS 2,99 dan 1,99, target di atas 4,00,
   target sudah tercapai, semester kosong, semua nilai E, pembulatan,
   dan IPK lintas semester.
6. Jalankan `flutter test` dan `flutter analyze`. Perbaiki sampai bersih.
7. Tampilkan ringkasan: file yang dibuat, hasil test, dan dua pertanyaan
   dosen yang mungkin muncul beserta jawabannya. Berhenti di sini,
   jangan lanjut ke UI.