# Naskah Demo Video (Durasi 3–5 Menit)

**Aplikasi:** Kalkulator IPK dan Rencana Studi  
**Penyaji:** I Putu Wirayudha Brahmananda (NIM 2401020059)  
**Target Durasi:** ± 4 menit 15 detik

---

## Persiapan Sebelum Merekam
- Pastikan database aplikasi dalam keadaan bersih (atau siapkan agar awal demo memperlihatkan **empty state** dengan jelas).
- Pastikan aplikasi berjalan lancar di emulator/HP dalam mode terang, dan fitur pengubah tema di Pengaturan siap didemonstrasikan.

---

## 00:00 – 00:30 | Pembukaan & Empty State (Beranda)
**Aksi di Layar:**
- Tampilkan layar **Beranda (`Kalkulator IPK`)** saat data masih kosong.
- Tunjukkan pesan *"Belum Ada Data Studi"* dan tombol **"Buka Daftar Semester"**.

**Narasi:**
> "Halo, saya I Putu Wirayudha Brahmananda dengan NIM 2401020059. Berikut adalah demo aplikasi **Kalkulator IPK dan Rencana Studi** yang dibangun menggunakan Flutter, Material 3, Provider, SQLite (`sqflite`), dan `fl_chart`.  
> Saat aplikasi pertama kali dibuka tanpa data, setiap layar menampilkan *empty state* yang rapi dan tidak melakukan pembagian dengan nol. Mari kita mulai dengan menekan tombol **Buka Daftar Semester**."

---

## 00:30 – 01:45 | CRUD Semester, Validasi Form, & Input Nilai Mata Kuliah
**Aksi di Layar:**
1. Tekan **Tambah Semester**, coba tekan **Simpan** dalam keadaan kosong untuk menunjukkan pesan validasi (*"Nama semester tidak boleh kosong."*).
2. Isi `"Semester 1"` lalu tekan **Simpan**.
3. Coba buat semester baru bernama `"semester 1"` untuk menunjukkan validasi anti-duplikat (*"Nama semester sudah ada, gunakan nama lain."*), lalu batalkan.
4. Masuk ke detail **Semester 1**. Tekan **Tambah Mata Kuliah**.
5. Coba isi SKS `7` untuk menunjukkan validasi SKS 1–6 (*"SKS harus bilangan bulat antara 1 sampai 6."*).
6. Masukkan 3 mata kuliah sesuai contoh uji:
   - `Pemrograman Dasar` — `3` SKS — Nilai `A`
   - `Matematika Diskrit` — `2` SKS — Nilai `B`
   - `Pengantar Sistem` — `3` SKS — Nilai `C`
7. Tunjukkan kartu ringkasan Semester 1 menampilkan **IPS 3,00**, **8 SKS**, **3 Mata Kuliah**, dan chip nilai huruf berwarna.
8. Edit satu mata kuliah lalu kembalikan, atau hapus satu data untuk menunjukkan dialog konfirmasi dan snackbar **Undo**.

**Narasi:**
> "Pada layar Daftar Semester, kita bisa menambah, mengubah nama, maupun menghapus semester dengan konfirmasi dan tombol *Undo*. Setiap form memiliki validasi jelas, termasuk mencegah nama semester duplikat dan membatasi SKS antara 1 sampai 6.  
> Di dalam Semester 1, setelah menambahkan mata kuliah dengan nilai A (3 SKS), B (2 SKS), dan C (3 SKS), IPS langsung terhitung tepat **3,00** dan tiap nilai huruf tampil dengan *color-coded chip*."

---

## 01:45 – 02:30 | Semester Kedua, Dashboard IPK, Tren, & Batas SKS
**Aksi di Layar:**
1. Kembali ke **Daftar Semester**, tambahkan `"Semester 2"`.
2. Tambahkan mata kuliah di Semester 2, misalnya:
   - `Struktur Data` — `4` SKS — Nilai `A`
   - `Basis Data` — `4` SKS — Nilai `B+`
   *(IPS Semester 2 = (16 + 14) / 8 = 3,75)*
3. Buka tab **Beranda**. Tunjukkan:
   - Kartu hero **IPK Kumulatif** (dihitung dari total seluruh mata kuliah lintas semester, bukan rata-rata IPS).
   - Badge tren IPS naik (`+0,75 IPS`).
   - Kartu **Total SKS** (`16 SKS`) dan **Batas SKS Depan** (`24 SKS` karena IPS terakhir ≥ 3,00).

**Narasi:**
> "Sekarang saya tambahkan Semester 2 dengan IPS 3,75. Di tab Beranda, kartu utama menampilkan **IPK Kumulatif** yang dihitung dari seluruh mata kuliah semua semester, lengkap dengan badge tren kenaikan IPS dibanding semester sebelumnya, total SKS kumulatif, serta **Batas SKS Depan** sebesar **24 SKS** karena IPS semester terakhir berada di atas atau sama dengan 3,00."

---

## 02:30 – 03:20 | Simulasi Target IPK
**Aksi di Layar:**
1. Buka tab **Simulasi** (`Simulasi Target IPK`).
2. Tunjukkan nilai default **Rencana SKS Semester Depan** otomatis mengikuti **Batas SKS** (`24 SKS`).
3. Uji 3 skenario menggunakan input teks atau slider:
   - **Target Tercapai (achievable):** misalnya target naik di atas IPK saat ini -> muncul kalimat *"Kamu butuh IPS minimal X,XX di semester depan"*.
   - **Target Sudah Tercapai (`alreadyAchieved`):** geser target ke `2,50` -> muncul *"Target sudah tercapai!"*.
   - **Target Tidak Mungkin (`impossible`):** geser target ke `4,00` (atau target tinggi dengan SKS sedikit) -> muncul *"Target tidak mungkin dicapai dalam satu semester"*.

**Narasi:**
> "Di layar Simulasi Target IPK, rencana SKS semester depan otomatis memakai batas SKS kita. Ketika kita mengatur target menggunakan kolom input atau slider, sistem langsung menghitung IPS minimal dengan pembulatan ke atas dua desimal. Jika target terlalu tinggi hingga butuh IPS di atas 4,00, aplikasi memberi peringatan bahwa target tidak mungkin dicapai dalam satu semester; dan jika IPK sudah melewati target, muncul status bahwa target sudah tercapai."

---

## 03:20 – 04:00 | Grafik IPS, Tema Gelap, & Uji Persistensi Data
**Aksi di Layar:**
1. Buka tab **Grafik** (`Grafik IPS`). Tunjukkan grafik garis `fl_chart` dengan animasi halus dan sentuh titik grafik untuk memunculkan *tooltip* IPS per semester.
2. Kembali ke **Beranda**, buka ikon **Pengaturan** (roda gigi di kanan atas).
3. Tunjukkan ringkasan **Aturan Bobot Nilai** dan **Aturan Batas SKS** yang dibaca langsung dari konfigurasi aturan.
4. Ubah **Tampilan Tema** ke **Mode Gelap**.
5. Tutup penuh aplikasi (*force close* / stop lalu jalankan ulang atau buka kembali dari launcher) untuk membuktikan data semester, mata kuliah, dan tema gelap tetap tersimpan.

**Narasi:**
> "Pada tab Grafik, perkembangan IPS tiap semester ditampilkan menggunakan `fl_chart` lengkap dengan animasi halus dan tooltip interaktif. Di halaman Pengaturan, mahasiswa juga bisa mengganti Mode Terang atau Mode Gelap serta melihat tabel bobot nilai dan batas SKS yang aktif.  
> Sekarang kita tutup aplikasi sepenuhnya dan buka kembali—seluruh data semester, mata kuliah, dan preferensi mode gelap tetap tersimpan persisten di perangkat berkat SQLite dan SharedPreferences. Terima kasih."
