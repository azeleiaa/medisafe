# Brief — MediSafe

**Nama:** MediSafe
**Slug:** medisafe
**Platform:** Android (Windows host — iOS tidak tersedia; kode tetap multi-platform)
**Bahasa antarmuka:** Indonesia penuh
**Penyimpanan:** Lokal di perangkat (sqflite + shared_preferences). Tidak pakai Supabase — permintaan eksplisit user mengalahkan default stack skill; dicatat sebagai asumsi yang disetujui implisit oleh prompt.

## Masalah
Pasien/keluarga lupa minum obat, kehilangan jejak stok, dan tidak punya data kepatuhan untuk kontrol ke dokter.

## Target pengguna
- Pasien rawat jalan dengan obat rutin
- Keluarga/orang tua yang mengaturkan obat anggota keluarga

## Fitur inti (5)
1. **Manajemen obat (CRUD):** nama (wajib), dosis per minum (mis. 1 tablet), frekuensi (1x/2x/3x sehari), lama hari (>0), stok awal (≥0). Simpan → generate seluruh jadwal otomatis.
2. **Jadwal otomatis & penandaan:** list jadwal harian/keseluruhan, status Belum Diminum / Tepat Waktu (Sudah Diminum) / Terlewat. Tombol "Sudah Diminum", tombol batal/reset (kembalikan stok).
3. **Peringatan stok:** banner/badge mencolok di beranda + daftar obat jika `floor(stok / (frekuensi × dosis)) ≤ 2` hari.
4. **Riwayat & statistik:** % kepatuhan keseluruhan + per obat + daftar diminum/terlewat.
5. **Bonus notifikasi lokal:** flutter_local_notifications, dijadwalkan per jam jadwal; izin Android ditangani; aman untuk E2E (mode test mematikan plugin).

## Gaya visual
Medis-bersih, teal (#0E9384) + navy gelap, kartu putih, radius 16, font Inter/system. Bahasa Indonesia, tombol besar ramah lansia.

## Asumsi (tanpa tanya — semua bisa disimpulkan)
- Platform: Android saja (host Windows; emulator Medium_Phone_API_37.0 sudah terhubung).
- Tanpa login — data lokal satu pengguna.
- Dosis per minum disimpan sebagai angka tablet (double) + label satuan default "tablet".
- Jadwal mulai hari ini (tanggal simpan) pukul jam aturan frekuensi.
- Notifikasi: channel default, izin diminta saat pertama tambah obat.

## Navigasi
Beranda (jadwal hari ini) → Obat → Tambah/Ubah → Jadwal → Riwayat. Bottom nav 4 tab.
