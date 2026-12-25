# PRD — MediSafe

> **Versi:** 1.0.2 · **Tanggal:** 25 Desember 2026 · **Platform:** Android 8.0+ (Flutter) · **Bahasa:** Indonesia penuh
> **Status:** Rilis (APK v1.0.2 tersedia di GitHub Releases)

## 1. Ringkasan
**MediSafe** adalah aplikasi pengingat dan pencatat minum obat untuk pasien maupun keluarga. Pengguna menambahkan obat (nama, dosis, frekuensi, lama pengobatan, stok), lalu aplikasi otomatis membuat seluruh jadwal minum obat, mengirim **notifikasi pengingat tepat waktu**, mencatat konsumsi obat (stok berkurang otomatis), memberi **peringatan stok menipis**, dan menampilkan **riwayat serta skor kepatuhan**.

Seluruh data tersimpan **lokal di perangkat** (sqflite), tanpa akun, tanpa cloud, dan tanpa koneksi internet.

## 2. Latar belakang & masalah
- Pasien/keluarga sering lupa minum obat pada jam yang tepat.
- Stok obat habis tanpa disadari karena tidak ada pencatatan pemakaian.
- Sulit mengetahui tingkat kepatuhan untuk dilaporkan saat kontrol ke dokter.
- Banyak aplikasi pengingat bergantung pada internet/akun dan antarmukanya berbahasa Inggris.

## 3. Tujuan & metrik keberhasilan
| Tujuan | Metrik |
|---|---|
| Pengingat tepat waktu | Notifikasi muncul pada menit jadwal (exact alarm `window=0`), tidak tertunda Doze/App Standby |
| Pencatatan mudah | Tandai diminum 1 ketukan, batal 1 ketukan/dialog |
| Stok terkendali | Peringatan muncul saat sisa ≤ 2 hari penuh |
| Kepatuhan terukur | Skor keseluruhan, per obat, dan riwayat per tanggal |
| Mandiri (offline) | Semua fitur berjalan tanpa internet/akun |

## 4. Target pengguna
- **Pasien rawat jalan** dengan 1–5 obat rutin.
- **Keluarga/orang tua** yang mengaturkan dan memantau kepatuhan anggota keluarga.
- Pengguna awam Android yang menginginkan antarmuka sederhana berbahasa Indonesia.

## 5. Prinsip desain & identitas
- **Palet putih–teal:** latar `#F6F8F7`, primer teal `#0D6E6E`, teal lembut `#E3F2F1`, sukses hijau `#E6F7EF`/`#005231`, bahaya merah `#FFEDEB`/`#910817`, peringatan oranye `#FFEDE4`/`#FFB783`/`#713700`, netral `#EFF1F0`/`#444747`.
- **Tipografi:** seluruh teks memakai **Plus Jakarta Sans** (dibundel lokal di `app/assets/fonts/`, bobot 400–800, lisensi SIL OFL 1.1).
- **Ikon aplikasi kustom:** kapsul obat miring putih/mint dengan centang teal di atas latar gradasi teal `#0A5C5C → #128F8A`; mendukung adaptive icon Android 8+ dan ikon notifikasi monokrom `ic_stat_medisafe`. Nama launcher: **MediSafe**.
- **Navigasi 3 tab:** `Jadwal`, `Obat`, `Riwayat` dengan tombol **+ Tambah Obat** (FAB) di tab utama; top bar dan FAB disembunyikan di halaman form.
- **Acuan visual:** 4 mockup PNG di `design/` (Jadwal Hari Ini, Daftar Obat, Tambah Obat, Riwayat & Kepatuhan).

## 6. Fitur & user stories

### 6.1 Manajemen obat (CRUD)
- Tambah, ubah, hapus obat, dan **tambah stok** dari kartu obat.
- Field form: **Nama Obat** (wajib), **Dosis per Minum** (angka) + **Satuan** (`tablet`, `kapsul`, `ml`, `tetes`, `sachet`), **Frekuensi** (1×/2×/3× sehari), **Lama Pengobatan** (hari, > 0), **Stok Awal** (≥ 0), dan **Pengingat Notifikasi Lokal** (on/off per obat).
- Pencarian obat di daftar Obat.
- Kartu obat menampilkan nama, dosis, frekuensi, jam otomatis, sisa stok, dan badge **Stok Aman** / **Stok Hampir Habis (N hari)**.
- Mengubah obat: jadwal yang sudah lewat/tertandai dipertahankan sebagai riwayat; jadwal mendatang yang belum ditandai dibuat ulang sesuai frekuensi & lama baru.

### 6.2 Jadwal Hari Ini
- Daftar jadwal minum obat hari ini, dikelompokkan per jam, dengan tanggal hari ini dan pil **Kepatuhan: N%**.
- Kartu jadwal menampilkan jam, nama obat, dosis, dan status chip:
  - **Aktif Sekarang** — jadwal dalam jendela aktif (jam jadwal s.d. +120 menit), kartu berbingkai teal dan menampilkan **Batas tepat waktu: HH:mm**.
  - **Belum Diminum** — jadwal mendatang (di luar jendela aktif).
  - **Tepat Waktu** — ditandai dalam ≤ 120 menit dari jadwal.
  - **Terlewat** — ditandai > 120 menit setelah jadwal, atau lewat 120 menit tanpa ditandai.
- Semua kartu yang belum diminum (aktif maupun mendatang) menampilkan tombol teal penuh **Tandai Diminum**.
- **Batal tandai:** lewat tombol **Batal** di snackbar setelah menandai, atau lewat dialog konfirmasi "Batalkan tandai?" pada kartu yang sudah diminum.
- Banner **Stok Hampir Habis** muncul di atas daftar jadwal bila ada obat bersisa ≤ 2 hari penuh, dengan tombol **Lihat** menuju tab Obat.

### 6.3 Notifikasi pengingat
- Pengingat lokal per jadwal mendatang dengan judul **"Waktunya minum obat 💊"** dan isi `"<Nama Obat>, <dosis> <satuan>"`.
- Memakai **exact alarm** (`AndroidScheduleMode.exactAllowWhileIdle`) agar tidak tertunda oleh Doze/App Standby, dengan izin `SCHEDULE_EXACT_ALARM` dan `USE_EXACT_ALARM`; fallback ke alarm inexact hanya bila perangkat menolak izin exact alarm.
- Izin `POST_NOTIFICATIONS` (Android 13+) diminta saat pertama kali dibuka; izin exact alarm diminta bila perlu.
- Kanal notifikasi **"Jadwal Minum Obat"** (`medisafe_jadwal`, importance high) dibuat sejak `initialize()` sehingga MediSafe langsung terdaftar di **Setelan → Notifikasi** dan penggunanya bisa memverifikasi/mengatur izin sejak awal (bukan baru setelah notifikasi pertama tampil).
- **Sinkronisasi ulang otomatis** (`sinkronkanNotifikasi`, diserialisasi antrean): semua alarm pending dibatalkan lalu jadwal mendatang yang belum diminum dan aktif pengingatnya dijadwalkan ulang saat:
  - aplikasi pertama dibuka / kembali aktif (`resumed`),
  - terdeteksi pergeseran jam perangkat (dicek tiap 5 detik membandingkan jam dinding vs stopwatch monoton),
  - tambah/ubah/hapus obat, tandai diminum, atau batal tandai.
- Notifikasi yang sudah tampil di status bar tidak dihapus saat sinkronisasi (hanya alarm *pending* yang dibatalkan).
- Alarm tetap terjadwal setelah reboot (`RECEIVE_BOOT_COMPLETED` + `ScheduledNotificationBootReceiver`).
- Pengingat bisa dimatikan per obat lewat switch di form.

### 6.4 Riwayat & Kepatuhan
- Kartu hero teal dengan **ring skor kepatuhan** keseluruhan (persen bulat, `–` bila belum ada jadwal jatuh tempo).
- Filter riwayat: **Semua**, **Tepat Waktu**, **Terlewat**.
- Riwayat per tanggal (terbaru dulu) berisi jam, nama obat, dosis, dan status tiap jadwal.
- Kartu **Kepatuhan per Obat** dengan persentase masing-masing obat.

### 6.5 Daftar user stories
1. Sebagai ibu, saya tambah "Amoxicillin 500mg, 1 tablet, 3× sehari, 5 hari, stok 20" → 15 jadwal otomatis terbentuk.
2. Sebagai pasien, saya lihat jadwal hari ini (07.00/13.00/19.00), tekan **Tandai Diminum** → stok berkurang 1, status jadi **Tepat Waktu**.
3. Sebagai pasien yang salah pencet, saya tekan **Batal** / **Batalkan Tandai** → status kembali **Belum Diminum**, stok kembali.
4. Sebagai keluarga, saya lihat banner **Stok Hampir Habis** saat sisa ≤ 2 hari penuh di Jadwal Hari Ini dan badge di Daftar Obat.
5. Sebagai pasien kontrol ke dokter, saya buka **Riwayat** → lihat skor kepatuhan + riwayat **Terlewat** + kepatuhan per obat.
6. Sebagai pasien, saya menerima notifikasi tepat pada jam jadwal walau aplikasi tertutup/layar mati, dan bisa mematikan pengingat per obat.

## 7. Daftar layar & navigasi
| id | Nama | Tujuan | Komponen utama | Navigasi |
|---|---|---|---|---|
| `jadwal` | Jadwal Hari Ini (tab 1) | Jadwal hari ini + status + tandai/batal | tanggal, judul, pil kepatuhan, banner stok menipis, kartu jadwal (jam, nama, dosis, chip, batas tepat waktu, tombol Tandai Diminum / Batal), snackbar undo | `/jadwal`, FAB + → form |
| `obat` | Daftar Obat (tab 2) | CRUD obat + stok | pencarian, kartu obat (nama, dosis, frekuensi, jam otomatis, sisa stok, badge), tombol Ubah, Tambah Stok, Hapus | `/obat`, FAB + → `tambah` |
| `obat-form` | Tambah/Ubah Obat | Input & validasi data obat | field Nama, Dosis + Satuan, Frekuensi 1×/2×/3×, Lama Pengobatan, Stok, switch Pengingat, tombol Simpan, pesan error validasi | `/obat/tambah`, `/obat/ubah/:id` |
| `riwayat` | Riwayat & Kepatuhan (tab 3) | Statistik & riwayat | ring kepatuhan, chip filter (Semua/Tepat Waktu/Terlewat), daftar per tanggal, kepatuhan per obat | `/riwayat` |

**Pola navigasi:** state tiap tab dipertahankan (`StatefulShellRoute`); tombol kembali dari tab mengarah ke **Jadwal**; tekan kembali dua kali untuk keluar. Dialog: Tambah Stok, Hapus Obat, Batalkan tandai.

## 8. Aturan bisnis
### 8.1 Penjadwalan otomatis
| Frekuensi | Jam minum |
|---|---|
| 1× sehari | 08.00 |
| 2× sehari | 08.00, 20.00 |
| 3× sehari | 07.00, 13.00, 19.00 |

- **Total jadwal = frekuensi × lama hari**, dimulai dari tanggal obat ditambahkan dan berurutan per hari.
- Jadwal yang jamnya sudah lewat saat obat ditambahkan tidak dibuatkan pengingat mundur (pengingat berikutnya adalah jadwal mendatang).

### 8.2 Status jadwal & batas keterlambatan
- **Batas tepat waktu = 120 menit** (`batasTerlambatMenit`).
- `pending` — belum ditandai, masih dalam jendela ≤ 120 menit (tampil **Aktif Sekarang** bila sudah masuk waktu, atau **Belum Diminum** bila belum waktunya).
- `taken` — ditandai ≤ 120 menit dari jadwal → **Tepat Waktu**.
- `late` — ditandai > 120 menit dari jadwal → tercatat diminum, tampil **Terlewat**.
- `missed` — lewat > 120 menit tanpa ditandai → **Terlewat**.
- Menandai jadwal yang belum waktunya menyimpan waktu tanda = jam jadwal (dihitung tepat waktu).

### 8.3 Stok
- Stok berkurang sebesar **dosis per minum** saat jadwal ditandai diminum.
- Stok kembali sebesar dosis saat tandai dibatalkan.
- **Sisa hari penuh** = `floor(stok / (frekuensi × dosis))`.
- **Stok menipis** bila sisa hari penuh **≤ 2**.
- Tambah Stok menambahkan jumlah tertentu ke stok saat ini (validasi > 0).

### 8.4 Kepatuhan
- **Kepatuhan (%)** = `jadwal diminum tepat waktu / jadwal yang waktunya sudah lewat × 100`.
- Jadwal masa depan tidak masuk perhitungan. Bila belum ada jadwal jatuh tempo → 0%, ditampilkan `–`.
- Dihitung keseluruhan, per obat, dan ditampilkan di ring Riwayat.

### 8.5 Validasi form obat
| Field | Aturan | Pesan error |
|---|---|---|
| Nama | tidak kosong | `Nama obat wajib diisi` |
| Dosis | > 0 | `Dosis harus lebih dari 0` |
| Frekuensi | 1, 2, atau 3 | `Frekuensi harus 1, 2, atau 3` |
| Lama hari | > 0 | `Lama pengobatan harus lebih dari 0 hari` |
| Stok | ≥ 0 | `Stok tidak boleh negatif` |

## 9. Alur pengguna utama (jadi acuan tes E2E Maestro)
- **A1 tambah-obat:** buka Obat → **+** → isi (Paracetamol, 1 tablet, 2×, 3 hari, stok 10) → Simpan → muncul di daftar + 6 jadwal di Jadwal.
- **A2 tandai-diminum:** Jadwal → tekan **Tandai Diminum** pada jadwal → chip jadi **Tepat Waktu**, stok berkurang.
- **A3 batal-reset:** tekan **Batal** di snackbar atau dialog **Batalkan Tandai** → kembali **Belum Diminum**, stok kembali.
- **A4 stok-menipis:** obat 3×/hari dosis 1 stok 7 → banner **Stok Hampir Habis** muncul (7/3 = 2 hari); stok 9 → tidak muncul.
- **A5 riwayat:** tandai 4 dari 5 jadwal yang jatuh tempo → Riwayat menunjukkan 80%.
- **A6 notifikasi:** ubah jam perangkat ke 12.59 lalu kembali ke aplikasi → alarm 13.00 terdaftar exact (`window=0`) dan notifikasi "Waktunya minum obat 💊 — Vitamin A, 1 tablet" muncul pukul 13.00.

Alur Maestro tersedia di `.maestro/flows/`: `tambah-obat`, `tandai-diminum`, `batal-reset`, `stok-menipis`, `riwayat`, plus tur 4 layar `.maestro/tour.yaml`.

## 10. Model data (sqflite `medisafe.db`, versi 2)
### Tabel `obat`
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PK | UUID v4 |
| `nama` | TEXT NOT NULL | Nama obat |
| `dosisPerMinum` | REAL NOT NULL | Dosis per minum |
| `satuanDosis` | TEXT NOT NULL | Default `tablet` |
| `frekuensi` | INTEGER NOT NULL | 1/2/3 per hari |
| `lamaHari` | INTEGER NOT NULL | > 0 |
| `stokAwal` | REAL NOT NULL | Stok awal |
| `stokSaatIni` | REAL NOT NULL | Stok berjalan |
| `dibuatPada` | TEXT NOT NULL | ISO-8601 |
| `pengingat` | INTEGER NOT NULL DEFAULT 1 | 1 = notifikasi aktif (ditambahkan di v2) |

### Tabel `jadwal`
| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PK | UUID v4 |
| `obatId` | TEXT NOT NULL FK → `obat(id)` ON DELETE CASCADE | |
| `namaObat` | TEXT NOT NULL | Snapshot nama untuk riwayat |
| `dosis` | REAL NOT NULL | Snapshot dosis |
| `jadwalPada` | TEXT NOT NULL | ISO-8601 waktu jadwal |
| `ditandaiPada` | TEXT NULL | ISO-8601 waktu ditandai; NULL = belum diminum |

Indeks: `idx_jadwal_obat(obatId)`, `idx_jadwal_waktu(jadwalPada)`.
Migrasi v1 → v2: `ALTER TABLE obat ADD COLUMN pengingat INTEGER NOT NULL DEFAULT 1`.

## 11. Arsitektur & teknologi
| Komponen | Pilihan |
|---|---|
| Framework | Flutter 3.50 / Dart 3.14 (Android; Android SDK 37, minSdk Flutter default) |
| State management | Riverpod (`NotifierProvider` `mediSafeProvider`) |
| Navigasi | `go_router` (`StatefulShellRoute` 3 tab) |
| Database | `sqflite` (`medisafe.db` v2) |
| Notifikasi | `flutter_local_notifications` + `timezone` (exact alarm, ID notifikasi = `hash(jadwal.id) & 0x7fffffff`) |
| Format tanggal | `intl` locale `id` |
| ID | `uuid` v4 |
| Font | Plus Jakarta Sans (lokal) |
| Lain-lain | `shared_preferences` tersedia (cadangan flag) |

**Struktur modul utama:**
- `lib/logic.dart` — aturan bisnis murni (jam frekuensi, generate jadwal, status, stok, kepatuhan) tanpa dependensi Flutter.
- `lib/models.dart` — model `Obat` & `Jadwal`.
- `lib/db.dart` — skema & operasi sqflite.
- `lib/providers.dart` — state Riverpod, validasi, mutasi data, `sinkronkanNotifikasi`.
- `lib/notifications.dart` — init izin, `jadwalkan` (exact + fallback), `batalkan`, `batalkanSemua` (pending saja).
- `lib/main.dart` — router, shell 3 tab, observer lifecycle & deteksi pergeseran jam.
- `lib/theme.dart` — palet & tema Plus Jakarta Sans.
- `lib/screens/jadwal.dart`, `medicines.dart`, `history.dart` — 3 layar utama + form obat.

## 12. Non-goals
- Tanpa akun, cloud, sinkronisasi antar-perangkat, atau backup online.
- Tanpa berbagi data antar-pengguna/keluarga via jaringan.
- Tanpa OCR resep, integrasi apotek, atau pembayaran.
- Tanpa versi iOS/desktop pada rilis ini (kode dibuat semulti-platform mungkin, target utama Android).
- Tanpa pengingat berbasis suara/getaran kustom atau snooze bertingkat (di luar lingkup v1).

## 13. Asumsi & batasan
- Zona waktu mengikuti perangkat pengguna.
- Notifikasi bergantung pada izin `POST_NOTIFICATIONS` (Android 13+) dan exact alarm (`SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`). Bila izin ditolak, aplikasi tetap berjalan dan pengingat memakai fallback inexact (bisa tertunda) atau tidak tampil.
- Pada perangkat dengan battery optimization agresif, pengguna mungkin perlu mengecualikan MediSafe dari optimasi baterai agar notifikasi selalu tepat.
- Data hilang bila aplikasi di-uninstall atau data aplikasi dihapus.
- APK rilis v1.0.0 ditandatangani debug key untuk keperluan uji coba/distribusi internal.
- Aplikasi hanya berbahasa Indonesia.

## 14. Kriteria penerimaan & pengujian
- **Unit & widget test (`flutter test`):** 9/9 lolos — 6 test logika (15 jadwal, jam otomatis 1×/2×/3×, batas terlewat 120 menit/14.30 vs 15.30, stok menipis 7 vs 9, kepatuhan 80%, status tepat waktu/terlewat) + 3 widget test (navigasi 3 tab, judul `judul-jadwal-hari-ini`, validasi form).
- **E2E Maestro:** 5/5 alur (`tambah-obat`, `tandai-diminum`, `batal-reset`, `stok-menipis`, `riwayat`) + tur 4 layar lolos di emulator Android.
- **Verifikasi notifikasi:** alarm terdaftar `window=0 exactAllowReason=policy_permission`; notifikasi muncul tepat pada jam jadwal (diuji pada emulator dengan mengubah jam ke 12.59 → notifikasi 13.00 muncul); notifikasi uji probe 20 detik muncul dengan ikon baru.
- **Verifikasi build release (v1.0.1–v1.0.2):** `res/raw/keep.xml` menjaga `drawable/ic_stat_medisafe` dari resource shrinker (tanpa ini `initialize()` gagal `invalid_icon` dan notifikasi tidak pernah dijadwalkan); APK release diuji di emulator: probe notifikasi muncul + ikon tampil, dan alur nyata tambah obat (Paracetamol 2× sehari) mendaftarkan 5 alarm exact (`window=0`).
- **Verifikasi E2E release v1.0.2:** kanal `medisafe_jadwal` langsung terbentuk saat aplikasi dibuka (terlihat di `dumpsys notification` & halaman Setelan → Notifikasi MediSafe); jam emulator diubah ke 12.57, tambah Vitamin A 3× sehari → alarm 13.00 `window=0`, layar dikunci, dan notifikasi **"Waktunya minum obat 💊 — Vitamin A, 1 tablet"** muncul tepat pukul 13.00 dengan ikon MediSafe.
- **UI:** 4 layar utama sesuai mockup di `design/` (1:1); tombol **Tandai Diminum** teal penuh di semua kartu belum diminum.

## 15. Rilis & distribusi
- **Repo:** https://github.com/azeleiaa/medisafe
- **Release v1.0.2:** https://github.com/azeleiaa/medisafe/releases/tag/v1.0.2
- **Download APK (langsung):** https://github.com/azeleiaa/medisafe/releases/download/v1.0.2/medisafe-v1.0.2.apk (±51 MB, Android 8.0+)
- **README:** https://github.com/azeleiaa/medisafe#readme (fitur, screenshot di `docs/screenshots/`, cara build & test)
- **Cara install:** download APK → buka → izinkan *Install unknown apps* bila diminta → Install → beri izin **Notifikasi**.
- **Troubleshooting notifikasi:** aktifkan izin Notifikasi, izin *Alarm & pengingat* (Android 12+), dan matikan optimasi baterai untuk MediSafe di HP dengan manajemen baterai agresif; buka aplikasi sekali setelah install agar pengingat disinkronkan.
- **Riwayat rilis:** v1.0.0 — rilis awal (notifikasi tidak muncul di APK release karena resource ikon `ic_stat_medisafe` terbuang oleh resource shrinker); v1.0.1 — perbaikan `res/raw/keep.xml` agar ikon notifikasi dipertahankan (versi 1.0.1+2); v1.0.2 — kanal notifikasi "Jadwal Minum Obat" dibuat sejak aplikasi dibuka sehingga MediSafe langsung muncul di Setelan → Notifikasi, versi 1.0.2+3, diuji E2E release dengan layar terkunci.

## 16. Roadmap (di luar rilis 1.0.0)
- Snooze pengingat & pengingat bertingkat.
- Ekspor riwayat kepatuhan (PDF/CSV) untuk kontrol dokter.
- Dukungan multi-profil anggota keluarga dalam satu perangkat.
- Versi iOS dan widget beranda.
- Kustomisasi jam minum per obat.
