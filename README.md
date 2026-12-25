<div align="center">
  <img src="design/icon/medisafe_icon_512.png" width="120" alt="Ikon MediSafe" />

  <h1>MediSafe</h1>
  <p><strong>Aplikasi pengingat &amp; pencatat minum obat untuk pasien dan keluarga.</strong><br/>
  Berbahasa Indonesia, data tersimpan lokal di perangkat (tanpa internet), notifikasi pengingat tepat waktu.</p>

  <p>
    <a href="https://github.com/azeleiaa/medisafe/releases/latest">
      <img src="https://img.shields.io/badge/Download%20APK-Android-0D6E6E?style=for-the-badge&logo=android&logoColor=white" alt="Download APK MediSafe" />
    </a>
    <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  </p>
</div>

---

## 📥 Download APK

**[⬇️ Download MediSafe v1.0.2 (APK)](https://github.com/azeleiaa/medisafe/releases/download/v1.0.2/medisafe-v1.0.2.apk)** · [Halaman rilis](https://github.com/azeleiaa/medisafe/releases/latest)

- **Platform:** Android 8.0+ (ARM)
- **Ukuran:** ±51 MB
- **Cara install:** download APK → buka file → izinkan *Install unknown apps* bila diminta → Install → beri izin **Notifikasi** saat pertama kali dibuka.
- **Catatan:** APK rilis ini ditandatangani dengan debug key untuk keperluan uji coba/distribusi internal.
- **Sudah download versi lama (v1.0.0/v1.0.1)?** v1.0.0: ikon notifikasi terbuang saat build release sehingga pengingat tidak dijadwalkan. v1.0.1: aplikasi belum terdaftar di Setelan → Notifikasi sebelum notifikasi pertama muncul. Silakan download ulang **v1.0.2** lalu install (timpa) di atasnya.

### 🔔 Kalau notifikasi belum muncul di HP
1. Buka **Setelan → Aplikasi → MediSafe → Notifikasi** → pastikan izin notifikasi **aktif** (dan kanal "Jadwal Minum Obat" tidak dimatikan).
2. Buka **Setelan → Aplikasi → MediSafe → Alarm & pengingat** (Android 12+) → aktifkan **Izinkan alarm & pengingat** agar pengingat tepat waktu.
3. Matikan optimasi baterai untuk MediSafe (mis. *Setelan → Baterai → Tidak dibatasi*), terutama di HP Xiaomi/Redmi, Oppo, Vivo, Samsung, dan Realme yang agresif mematikan aplikasi latar belakang.
4. Buka aplikasi sekali setelah install/mengubah jam HP agar pengingat disinkronkan ulang otomatis.

> Semua data obat, jadwal, dan riwayat tersimpan di database lokal perangkat — tidak dikirim ke server mana pun.

---

## ✨ Fitur

- **Jadwal Hari Ini** — daftar jadwal minum obat per jam dengan kartu aktif, tombol **Tandai Diminum**, batas tepat waktu, dan ringkasan kepatuhan harian.
- **Pengingat otomatis** — jadwal dibuat otomatis saat obat ditambahkan:
  - 1× sehari → 08.00
  - 2× sehari → 08.00, 20.00
  - 3× sehari → 07.00, 13.00, 19.00
  - Total jadwal = frekuensi × lama pengobatan.
- **Notifikasi lokal** — pengingat minum obat memakai *exact alarm* agar tidak tertunda, otomatis disinkronkan ulang saat jam perangkat berubah atau aplikasi dibuka kembali, serta tetap terjadwal setelah perangkat restart (ikon notifikasi dijamin tidak terbuang di build release lewat `res/raw/keep.xml`, dan kanal "Jadwal Minum Obat" dibuat sejak aplikasi dibuka agar MediSafe langsung muncul di Setelan → Notifikasi).
- **Tandai diminum / batalkan** — stok otomatis berkurang saat diminum dan kembali saat ditandai batal; tersedia lewat tombol **Batal** di snackbar atau dialog.
- **Peringatan stok menipis** — muncul bila sisa stok tidak cukup lebih dari 2 hari.
- **Daftar Obat** — CRUD obat lengkap: tambah, ubah, hapus, tambah stok, pencarian, dan badge stok aman/menipis.
- **Riwayat & Kepatuhan** — ring skor kepatuhan, filter Semua / Tepat Waktu / Terlewat, riwayat per tanggal, dan kepatuhan per obat.
- **Desain baru putih–teal** — antarmuka 3 tab (Jadwal, Obat, Riwayat) dengan font **Plus Jakarta Sans** dan ikon aplikasi kustom.

### Aturan utama
| Aturan | Nilai |
|---|---|
| Terlewat | Lebih dari **120 menit** setelah jadwal |
| Stok | Berkurang per dosis saat ditandai minum, kembali saat batal |
| Stok menipis | `floor(stok / (frekuensi × dosis)) ≤ 2` |
| Kepatuhan | `diminum tepat waktu / jadwal yang sudah lewat × 100%` |

---

## 📸 Tampilan

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/jadwal.png" width="230" alt="Jadwal Hari Ini" /><br/><sub><b>Jadwal Hari Ini</b></sub></td>
    <td align="center"><img src="docs/screenshots/obat.png" width="230" alt="Daftar Obat" /><br/><sub><b>Daftar Obat</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/obat-form.png" width="230" alt="Tambah Obat" /><br/><sub><b>Tambah / Ubah Obat</b></sub></td>
    <td align="center"><img src="docs/screenshots/riwayat.png" width="230" alt="Riwayat &amp; Kepatuhan" /><br/><sub><b>Riwayat &amp; Kepatuhan</b></sub></td>
  </tr>
</table>

Mockup desain asli tersedia di folder [`design/`](design/).

---

## 🛠 Teknologi

- **Flutter 3.50** (Dart) — Android
- **Riverpod** — manajemen state
- **go_router** — navigasi 3 tab
- **sqflite** — database lokal (v2)
- **flutter_local_notifications + timezone** — pengingat terjadwal (exact alarm)
- **intl** — format tanggal & jam Bahasa Indonesia
- **Plus Jakarta Sans** — font aplikasi (dibundel lokal di `app/assets/fonts/`)

---

## 📁 Struktur Proyek

```
.
├── app/                    # Source code Flutter (lib/, android/, test/, assets/)
│   ├── lib/
│   │   ├── main.dart       # Router, shell 3 tab, observer jam aplikasi
│   │   ├── logic.dart      # Aturan bisnis murni (jadwal, terlewat, stok, kepatuhan)
│   │   ├── db.dart         # Skema & operasi sqflite
│   │   ├── providers.dart  # State Riverpod + sinkronisasi notifikasi
│   │   ├── notifications.dart # Exact alarm & notifikasi lokal
│   │   ├── theme.dart      # Palet & tema (putih/teal, Plus Jakarta Sans)
│   │   └── screens/        # Jadwal, Obat, Riwayat
│   └── test/               # Unit & widget test
├── design/                 # Mockup PNG baru, ikon, aset showcase
├── docs/                   # Brief, PRD, status, screenshot README
├── tools/                  # Generator ikon aplikasi (Python)
└── .maestro/               # Alur E2E Maestro
```

---

## 🚀 Menjalankan dari Source

```bash
cd app
flutter pub get
flutter run
```

Build APK release:

```bash
cd app
flutter build apk --release
# hasil: app/build/app/outputs/flutter-apk/app-release.apk
```

### Testing

```bash
cd app
flutter test                          # 9 unit & widget test
maestro --device emulator-5554 test .maestro/tour.yaml
maestro --device emulator-5554 test .maestro/flows/<alur>.yaml
```

Alur E2E tersedia di `.maestro/flows/`: `tambah-obat`, `tandai-diminum`, `batal-reset`, `stok-menipis`, `riwayat`.

---

## 📄 Lisensi

Proyek ini dibuat untuk keperluan pembelajaran/pengembangan aplikasi kesehatan pribadi. Font **Plus Jakarta Sans** menggunakan lisensi [SIL Open Font License 1.1](app/assets/fonts/OFL.txt).
