# PRD — MediSafe

## 1. Ringkasan
MediSafe membantu pasien/keluarga mengatur jadwal minum obat dan mencatat kepatuhan. Semua teks Indonesia. Data lokal (sqflite untuk obat & jadwal, shared_preferences untuk flag izin/onboarding). Target Android (kode multi-platform).

## 2. Target pengguna
- Pasien dengan 1–5 obat rutin.
- Keluarga yang memantau kepatuhan orang tua/anak.

## 3. User stories
1. Sebagai ibu, saya tambah "Amoxicillin 500mg, 1 tablet, 3x sehari, 5 hari, stok 20" → 15 jadwal otomatis muncul di Beranda.
2. Sebagai pasien, saya lihat jadwal hari ini (07.00/13.00/19.00), tekan "Sudah Diminum" → stok berkurang 1, status jadi Tepat Waktu.
3. Sebagai pasien yang salah pencet, saya tekan "Batalkan" → status kembali Belum Diminum, stok kembali.
4. Sebagai keluarga, saya lihat banner merah "Stok menipis" saat sisa ≤ 2 hari penuh di Beranda & daftar Obat.
5. Sebagai pasien kontrol ke dokter, saya buka Riwayat → lihat 80% kepatuhan + daftar Terlewat.
6. Sebagai pasien, saya dapat notifikasi tiap jam jadwal (bisa dimatikan).

## 4. Daftar layar
| id | Nama | Tujuan | Komponen | Navigasi |
|---|---|---|---|---|
| home | Beranda | Jadwal hari ini + banner stok | banner stok, kartu jadwal (jam, nama, dosis, status chip, tombol Diminum/Batal), progress hari ini | tab 1, → obat-form |
| obat | Daftar Obat | CRUD obat + badge stok | kartu obat (nama, dosis, frekuensi, sisa hari, badge), FAB tambah, swipe/edit-hapus | tab 2 |
| obat-form | Tambah/Ubah Obat | Input validasi | field nama, dosis angka+satuan, frekuensi segmented 1x/2x/3x, lama hari, stok awal, tombol Simpan, error text | dari home/obat |
| jadwal | Jadwal | Semua jadwal per hari | group tanggal, chip status, filter (Semua/Belum/Terlewat/Diminum) | tab 3 |
| riwayat | Riwayat & Statistik | Kepatuhan | ring keseluruhan %, kartu per-obat %, list diminum/terlewat | tab 4 |

## 5. Alur pengguna utama (jadi tes E2E)
- **A1 tambah-obat:** buka Obat → Tambah → isi (Paracetamol, 1 tablet, 2x, 3 hari, stok 10) → Simpan → muncul di daftar + 6 jadwal di Jadwal.
- **A2 tandai-diminum:** Beranda → tekan "Sudah Diminum" pada jadwal pertama → chip jadi "Tepat Waktu", stok berkurang.
- **A3 batal-reset:** tekan "Batalkan" → kembali "Belum Diminum", stok kembali.
- **A4 stok-menipis:** obat 3x/hari stok 7 → banner "Stok menipis" muncul (7/3=2 hari). Stok 9 → tidak muncul.
- **A5 riwayat:** tandai 4 dari 5 jadwal → Riwayat menunjukkan 80%.

## 6. Model data (sqflite)
**medicines:** id TEXT PK, name TEXT NOT NULL, dosePerIntake REAL NOT NULL, doseUnit TEXT DEFAULT 'tablet', frequencyPerDay INTEGER (1/2/3), durationDays INTEGER >0, initialStock REAL ≥0, currentStock REAL, createdAt ISO, notificationEnabled INTEGER.
**schedules:** id TEXT PK, medicineId FK CASCADE, medicineName TEXT, dose REAL, scheduledAt ISO, takenAt ISO NULLABLE, status TEXT ('pending'|'taken'|'missed'), notified INTEGER.
Aturan generate: total = frekuensi × lama hari. Jam: 1x=[8:00], 2x=[8:00,20:00], 3x=[7:00,13:00,19:00], mulai hari ini berurutan.
Status runtime: `missed` jika now > scheduledAt+120 mnt & belum ditandai; `taken` menyimpan takenAt; tepat-waktu vs terlewat dihitung dari selisih takenAt−scheduledAt (≤120 mnt = Tepat Waktu, >120 = Terlewat — tetap tercatat diminum tapi flag late).
Stok: −dosis saat tandai, +dosis saat batal. Sisa hari = floor(stok / (frekuensi×dosis)). Warning jika ≤2.
Kepatuhan = taken / (taken + missed + pending-yang-waktunya-lewat) ×100. Pending masa depan tidak dihitung.

## 7. Non-goals
- Tanpa akun/cloud/sync, tanpa berbagi antar-perangkat, tanpa resep OCR, tanpa integrasi apotek.

## 8. Asumsi
- Zona waktu perangkat. Notifikasi memakai ID = hash schedule. Mode E2E (`--dart-define=E2E=true` / const test) menonaktifkan plugin notifikasi agar tidak error di emulator tanpa Play Services.
- Izin notifikasi Android 13+ diminta runtime via permission_handler path (atau plugin notifikasi sendiri), fallback diam.
