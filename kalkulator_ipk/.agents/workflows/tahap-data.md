---
description: Tahap 2, database, repository, dan Provider
---

1. Baca rules proyek dan pastikan test tahap logika masih hijau.
2. Buat lib/data/database_helper.dart (sqflite): tabel semester dan course,
   relasi semester_id, hapus semester ikut menghapus mata kuliahnya.
3. Buat repository di lib/data untuk CRUD semester dan mata kuliah.
4. Buat provider di lib/providers yang memuat data, menghitung IPS/IPK lewat
   gpa_calculator, dan menyimpan status loading, error, dan data kosong.
5. Validasi: nama tidak kosong, SKS bulat 1-6, nilai dari daftar,
   nama semester tidak duplikat, target IPK 0,00-4,00.
6. Jalankan `flutter analyze` dan `flutter test`. Berhenti setelah bersih.