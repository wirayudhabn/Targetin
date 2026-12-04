# Daftar Pertanyaan Dosen & Jawaban Singkat (Persiapan Demo UAS)

Dokumen ini berisi 10 pertanyaan yang berpotensi ditanyakan dosen saat demo proyek **Kalkulator IPK dan Rencana Studi**, beserta jawaban ringkas dan hasil latihan perubahan aturan.

---

### 1. Di mana letak aturan bobot nilai dan batas SKS disimpan?
Semua angka aturan bisnis disimpan terpusat di satu file konfigurasi, yaitu [`lib/services/grading_rules.dart`](../lib/services/grading_rules.dart) pada kelas `GradingRules` dan `CreditLimitRule`. File perhitungan [`lib/services/gpa_calculator.dart`](../lib/services/gpa_calculator.dart), validator [`lib/services/input_validator.dart`](../lib/services/input_validator.dart), dan UI di [`lib/screens/settings_screen.dart`](../lib/screens/settings_screen.dart) semuanya membaca langsung dari `GradingRules` tanpa angka ajaib (*magic numbers*).

---

### 2. Bagaimana cara mengubah batas SKS 24 menjadi 22 saat demo?
Buka [`lib/services/grading_rules.dart`](../lib/services/grading_rules.dart), lalu pada daftar `GradingRules.creditLimitRules` ubah `maxCredits: 24` menjadi `maxCredits: 22`:
```dart
CreditLimitRule(minIpsInHundredths: 300, maxCredits: 22),
```
Cukup ubah satu angka tersebut tanpa menyentuh `gpa_calculator.dart` atau file UI.

**Hasil Latihan Perubahan Aturan (sudah diuji dengan `flutter test`):**
Ketika `maxCredits: 24` diubah sementara menjadi `22` lalu dijalankan `flutter test`, hasilnya **23 test lulus dan 3 test gagal** karena masih mengharapkan angka lama `24`:
1. `test/gpa_calculator_test.dart` — *Contoh 1: A (3 SKS), B (2 SKS), C (3 SKS) -> IPS 3,00, batas SKS 24* (`Expected: <24>, Actual: <22>`)
2. `test/gpa_calculator_test.dart` — *Batas tepat 3,00 -> 24 SKS* (`Expected: <24>, Actual: <22>`)
3. `test/study_data_and_provider_test.dart` — *Status awal kosong dan menghitung IPS/IPK/batas SKS setelah CRUD* (`Expected: <24>, Actual: <22>`)

Hal ini membuktikan bahwa logika aplikasi dan unit test terhubung langsung ke satu sumber kebenaran di `GradingRules`. *(Nilai di `grading_rules.dart` sudah dikembalikan ke `24` agar sesuai aturan wajib dan seluruh 26 test kembali hijau).*

---

### 3. Bagaimana cara menghindari kesalahan *floating point* saat menghitung IPS, IPK, dan pembulatan?
Di [`lib/services/gpa_calculator.dart`](../lib/services/gpa_calculator.dart), seluruh perhitungan dilakukan dalam **aritmetika integer**: bobot nilai disimpan dalam skala puluhan (`GradingRules.gradeWeightsInTenths`, misal `B+ = 35`), lalu dikalikan faktor `10` ke skala ratusan (`scaleFactor = 100`). Pembagian dilakukan dengan fungsi `_divideRoundHalfUp` yang memeriksa `remainder * 2 >= denominator` agar pembulatan `x,xx5` selalu naik secara eksak sebelum dibagi `100` di langkah paling akhir.

---

### 4. Kenapa IPK tidak dihitung sebagai rata-rata IPS tiap semester?
Karena bobot tiap semester bisa berbeda jumlah SKS-nya. Di `GpaCalculator.calculateIpk`, seluruh `Course` dari semua `Semester` digabungkan lalu dihitung total `(SKS × bobot) / total SKS`. Sebagai contoh pada unit test, Semester 1 (A, 6 SKS → IPS `4,00`) dan Semester 2 (C, 2 SKS → IPS `2,00`) menghasilkan rata-rata IPS `3,00`, padahal IPK sebenarnya adalah `(24 + 4) / 8 = 3,50`.

---

### 5. Apa yang terjadi jika total SKS masih 0 atau semester masih kosong?
`GpaCalculator.calculateIps` memeriksa `if (totalCredits <= 0) return null;` sehingga tidak pernah terjadi pembagian dengan nol (`NaN`/`Infinity`). Di UI, nilai `null` diformat oleh `formatGpa` menjadi `"-"` dan layar menampilkan *empty state* yang mengajak pengguna menambah data.

---

### 6. Mengapa hasil simulasi target IPK dibulatkan ke atas (*ceil*) pada 2 desimal, bukan *round half up*?
Jika hasil simulasi `3,7714...` dibulatkan ke bawah menjadi `3,77`, maka mahasiswa yang mendapat IPS `3,77` belum tentu mencapai target IPK yang diminta. Karena itu `GpaCalculator.simulateTargetIps` memakai pembulatan ke atas integer `(numerator + nextSemesterCredits - 1) ~/ nextSemesterCredits` menjadi `3,78` agar IPS minimal yang disarankan benar-benar cukup mencapai target.

---

### 7. Mengapa memilih `Provider` untuk *state management*?
`Provider` (`ChangeNotifierProvider` + `Consumer`) merupakan solusi resmi yang direkomendasikan tim Flutter, ringan, minim *boilerplate*, dan mudah dipahami alur datanya: UI memanggil method di `StudyProvider` (seperti `addCourse`), `StudyProvider` memperbarui SQLite lewat `StudyRepository`, memuat ulang daftar semester, lalu memanggil `notifyListeners()` agar semua layar (`Dashboard`, `Semester`, `Simulasi`, `Grafik`) otomatis sinkron.

---

### 8. Bagaimana data disimpan agar tetap ada setelah aplikasi ditutup, dan bagaimana relasi tabelnya?
Data disimpan secara lokal menggunakan `sqflite` di [`lib/data/database_helper.dart`](../lib/data/database_helper.dart) pada file database `kalkulator_ipk.db` dengan dua tabel: `semesters` (`id`, `name UNIQUE`, `order_index`) dan `courses` (`id`, `semester_id`, `name`, `credits`, `grade`). Foreign key diaktifkan lewat `PRAGMA foreign_keys = ON` dengan `ON DELETE CASCADE`, sehingga menghapus satu semester otomatis menghapus seluruh mata kuliahnya.

---

### 9. Bagaimana cara memastikan validasi input berjalan di UI maupun di logika?
Aturan validasi disatukan di [`lib/services/input_validator.dart`](../lib/services/input_validator.dart): nama semester tidak kosong dan tidak duplikat (case-insensitive), nama mata kuliah tidak kosong, SKS bilangan bulat 1–6, nilai huruf wajib dari `GradingRules.validGrades`, dan target IPK `0,00`–`4,00`. Validator ini dipakai langsung oleh `TextFormField`/`DropdownButtonFormField` di UI dan dicek ulang oleh `StudyProvider` sebelum menulis ke database.

---

### 10. Bagaimana arsitektur folder memisahkan logika bisnis dari tampilan UI?
Proyek membagi tanggung jawab ke folder terpisah:
- `lib/models/`: kelas data `Semester` dan `Course` (`toMap`/`fromMap`).
- `lib/services/`: aturan bisnis (`GradingRules`), kalkulasi murni (`GpaCalculator`), dan validasi (`InputValidator`) tanpa impor widget Flutter.
- `lib/data/`: akses SQLite (`DatabaseHelper`, `StudyRepository`).
- `lib/providers/`: pengelola state (`StudyProvider`, `ThemeProvider`).
- `lib/screens/` & `lib/widgets/`: antarmuka Material 3 yang hanya membaca state dan memicu aksi Provider.
