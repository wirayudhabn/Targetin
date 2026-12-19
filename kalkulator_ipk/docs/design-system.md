# Design System — Kalkulator IPK dan Rencana Studi

Dokumen ini disusun menggunakan panduan **ui-ux-pro-max** untuk stack **Flutter (Material 3)** dengan gaya *Minimalism & Swiss Style* yang bersih, terstruktur, dan fokus pada keterbacaan data akademik.

---

## 1. Palet Warna (Color Palette)

Menggunakan pendekatan *Education Teal* sebagai warna utama, *Amber* sebagai aksen aksi/target, serta warna semantik yang jelas untuk status akademik.

### Mode Terang (Light Mode)
| Token | Hex | Rasio Kontras | Penggunaan |
|---|---|---|---|
| `primary` | `#0F766E` | 5,47:1 (vs `#FFFFFF`) | Aksi utama, tombol primer, teks teal kecil di atas latar terang, highlight kartu IPK |
| `brandTealLarge` | `#0D9488` | 3,74:1 (vs `#FFFFFF`) | Khusus elemen besar: garis grafik IPS, ikon besar, judul tebal (>= 18pt / 14pt bold) |
| `onPrimary` | `#FFFFFF` | 5,47:1 (vs `#0F766E`) | Teks/ikon di atas warna `primary` |
| `primaryContainer` | `#CCFBF1` | - | Latar chip aktif, container ringan |
| `onPrimaryContainer` | `#115E59` | > 7:1 | Teks di atas `primaryContainer` |
| `secondary` | `#115E59` | 7,52:1 (vs `#FFFFFF`) | Elemen pendukung, ujung gradasi kartu hero, & indikator sekunder |
| `tertiary` / Accent | `#D97706` | Penanda target simulasi, batas SKS, dan aksen perhatian |
| `background` / `surface` | `#F4FBF9` | Latar belakang utama layar |
| `surfaceContainerLow` | `#FFFFFF` | Latar belakang `Card` standar |
| `surfaceContainerHigh` | `#E6F4F1` | Latar belakang section/input terisi |
| `onSurface` | `#0F172A` | Teks utama (kontras > 4.5:1) |
| `onSurfaceVariant` | `#475569` | Teks sekunder, label, subtitle |
| `outlineVariant` | `#CBD5E1` | Garis pemisah tipis dan border kartu |
| `error` | `#DC2626` | Pesan error validasi & tombol hapus |

### Mode Gelap (Dark Mode)
| Token | Hex | Penggunaan |
|---|---|---|
| `primary` | `#2DD4BF` | Aksi utama, garis grafik IPS, highlight kartu IPK |
| `onPrimary` | `#042F2E` | Teks/ikon di atas warna `primary` |
| `primaryContainer` | `#115E59` | Latar chip aktif & container |
| `onPrimaryContainer` | `#CCFBF1` | Teks di atas `primaryContainer` |
| `secondary` | `#5EEAD4` | Elemen pendukung |
| `tertiary` / Accent | `#FBBF24` | Penanda target simulasi & aksen |
| `background` / `surface` | `#0B1314` | Latar belakang utama layar |
| `surfaceContainerLow` | `#121E20` | Latar belakang `Card` standar |
| `surfaceContainerHigh` | `#1A2B2E` | Latar belakang section/input terisi |
| `onSurface` | `#F1F5F9` | Teks utama |
| `onSurfaceVariant` | `#94A3B8` | Teks sekunder, label, subtitle |
| `outlineVariant` | `#283E42` | Garis pemisah dan border kartu |
| `error` | `#F87171` | Pesan error validasi & konfirmasi hapus |

---

## 2. Tipografi (Typography)

Menggunakan skala tipografi Material 3 dengan penekanan pada angka tabular (`FontFeature.tabularFigures()`) untuk seluruh nilai IPK, IPS, dan SKS agar sejajar rapi di kartu maupun daftar.

| Peran | Gaya Material 3 | Ukuran & Bobot | Penggunaan |
|---|---|---|---|
| Angka IPK Utama | `displayMedium` | 42px, Bold (`w700`), `tabularFigures` | Angka IPK besar pada kartu hero Dashboard |
| Judul Layar / Section | `titleLarge` | 20px, SemiBold (`w600`) | Judul AppBar & header bagian |
| Subjudul / Nama Kartu | `titleMedium` | 16px, SemiBold (`w600`) | Nama semester, nama mata kuliah |
| Teks Isi | `bodyMedium` | 14px, Regular (`w400`) | Deskripsi, hasil simulasi, info batas SKS |
| Label & Badge | `labelMedium` | 12px, SemiBold (`w600`) | Chip nilai huruf, label statistik |

---

## 3. Spacing & Radius

Skala spasi kelipatan `4dp` agar tata letak konsisten dan lapang:
- `xs`: `4dp` (jarak antar elemen mikro, ikon-teks)
- `sm`: `8dp` (jarak antar chip/baris rapat)
- `md`: `12dp` (jarak antar item daftar)
- `lg`: `16dp` (padding standar layar dan isi kartu)
- `xl`: `24dp` (jarak antar section utama)
- `cardRadius`: `16dp` (sudut kartu utama)
- `chipRadius`: `10dp` (sudut chip nilai huruf)

---

## 4. Gaya Kartu IPK (Hero Card)

Kartu IPK di Dashboard menjadi pusat perhatian visual:
- **Bentuk**: Rounded rectangle `16dp` dengan gradasi halus dari `primary` ke `secondary` (mode terang: `#0F766E` → `#115E59`; mode gelap: `#115E59` → `#0F3D3E`) agar seluruh teks putih memenuhi kontras >= 4,5:1.
- **Konten**:
  1. Label `"IPK Kumulatif"` + badge predikat/status bila tersedia data.
  2. Angka IPK besar (`42px`, `tabularFigures`, format 2 desimal mis. `3,45`), atau `"-"` saat belum ada data.
  3. Indikator tren dibanding semester sebelumnya (ikon panah naik hijau / turun merah / stabil).
  4. Baris ringkasan bawah: **Total SKS** dan **Batas SKS Semester Depan**.

---

## 5. Chip Warna per Nilai Huruf

Setiap nilai huruf (`A`, `B+`, `B`, `C+`, `C`, `D`, `E`) memiliki warna berbeda agar mahasiswa dapat memindai performa mata kuliah secara cepat:

| Nilai | Bobot | Warna Latar (Terang) | Warna Teks (Terang) | Warna Latar (Gelap) | Warna Teks (Gelap) |
|---|---|---|---|---|---|
| `A` | 4,0 | `#DCFCE7` (Hijau muda) | `#166534` | `#14532D` | `#86EFAC` |
| `B+` | 3,5 | `#CCFBF1` (Teal muda) | `#115E59` | `#134E4A` | `#5EEAD4` |
| `B` | 3,0 | `#DBEAFE` (Biru muda) | `#1E40AF` | `#1E3A8A` | `#93C5FD` |
| `C+` | 2,5 | `#FEF3C7` (Amber muda) | `#92400E` | `#78350F` | `#FCD34D` |
| `C` | 2,0 | `#FFEDD5` (Oranye muda) | `#9A3412` | `#7C2D12` | `#FDBA74` |
| `D` | 1,0 | `#FCE7F3` (Rose muda) | `#9D174D` | `#831843` | `#F9A8D4` |
| `E` | 0,0 | `#FEE2E2` (Merah muda) | `#991B1B` | `#7F1D1D` | `#FCA5A5` |
