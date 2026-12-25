# STATUS — MediSafe (laporan akhir)

## Ringkasan
Aplikasi Flutter **MediSafe** (Bahasa Indonesia, data lokal sqflite) selesai dengan **desain baru** (putih/teal #0D6E6E, navigasi bawah 3 tab: Jadwal, Obat, Riwayat) sesuai 4 mockup PNG di `design/`: Jadwal Hari Ini, Daftar Obat, Tambah/Ubah Obat, Riwayat & Kepatuhan. 9 unit/widget test lolos, 5/5 alur E2E Maestro lolos di emulator Android.

## Lingkungan
Flutter 3.50.3, Android emulator Medium_Phone_API_37.0 (emulator-5554), Maestro 2.13.0. iOS tidak tersedia (host Windows) → platform android saja. Penyimpanan lokal sqflite (database v2, kolom `pengingat`).

## Tahapan — semua done
| Tahap | Status |
|---|---|
| intake | done — `docs/brief.md` |
| design | done — redesain: 4 PNG baru di `design/` (putih/teal, 3 tab) |
| build | done — APK debug `app/build/app/outputs/flutter-apk/app-debug.apk`, tur 4 layar desain baru |
| test | done — 5/5 Maestro lolos |
| fix | done — semantik ganda dirapikan, label form lama disesuaikan dengan desain baru |

## Fitur
- CRUD obat + jadwal otomatis (frekuensi × lama hari; jam 1x=08.00, 2x=08.00/20.00, 3x=07.00/13.00/19.00).
- Jadwal Hari Ini: tandai diminum (stok berkurang), batal tandai via kartu/SnackBar "Batal" (stok kembali), batas tepat waktu 2 jam.
- Daftar Obat: pencarian, Ubah (termasuk Hapus Obat), Tambah Stok, badge stok aman/menipis.
- Riwayat & Kepatuhan: ring skor, filter Semua/Tepat Waktu/Terlewat, riwayat per tanggal, kepatuhan per obat.
- Pengingat notifikasi lokal (flutter_local_notifications) dengan switch aktif/nonaktif per obat.

## Tes
- `flutter test`: 9/9 (6 logika: 15 jadwal, jam otomatis, 14.30 vs 15.30, stok 7 vs 9, kepatuhan 80% + 3 widget untuk 3 tab & validasi form).
- Maestro android (desain baru): tambah-obat ✅ (termasuk dialog Tambah Stok), tandai-diminum ✅, batal-reset ✅, stok-menipis ✅, riwayat ✅ + tur 4 layar ✅.
- Perbaikan: crash assertion `_dependents.isEmpty` setelah konfirmasi dialog Tambah Stok — controller TextField dialog dipindah ke State milik dialog agar dibuang setelah route benar-benar unmount.
- Perbaikan UI Jadwal Hari Ini: semua kartu jadwal yang belum diminum (pending, termasuk yang belum masuk jendela aktif) kini menampilkan tombol teal "Tandai Diminum" penuh sesuai mockup, bukan hanya kartu yang bisa diketuk. Kartu tetap menampilkan chip "Belum Diminum"; kartu aktif tetap berbingkai teal + chip "Aktif Sekarang" + batas tepat waktu.
- Uji notifikasi lokal: `AndroidManifest.xml` dilengkapi permission `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, serta receiver `ScheduledNotificationReceiver` dan `ScheduledNotificationBootReceiver`. Diuji di emulator dengan probe notifikasi 20 detik (via `--dart-define=NOTIF_PROBE=true`, lalu probe dihapus dari build final): notifikasi "Tes Notifikasi MediSafe" muncul di shade dan terverifikasi lewat `dumpsys notification`; alarm obat juga terdaftar di `dumpsys alarm`. Build final sudah bersih tanpa probe.
- Keadaan akhir: data aplikasi di emulator direset (`pm clear com.medisafe.medisafe`) lalu dibuka segar ke tampilan awal kosong; izin notifikasi diberikan agar siap pakai.
- Perbaikan notifikasi tidak muncul tepat waktu: alarm sebelumnya memakai mode `inexactAllowWhileIdle` sehingga Android memberi jendela tunda hingga 1 jam (di emulator alarm 13:00 tertunda oleh battery saver/App Standby). Kini memakai `exactAllowWhileIdle` + izin `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` (fallback inexact bila perangkat menolak), dan semua pengingat disinkronkan ulang saat aplikasi dibuka (`sinkronkanNotifikasi`: batalkan alarm lama, jadwalkan ulang jadwal mendatang yang belum diminum). Uji di emulator: alarm probe terjadwal tepat (window=0) dan notifikasi "Tes Notifikasi MediSafe" muncul persis pada waktunya.
- Sinkronisasi pengingat saat jam perangkat berubah: pengingat dijadwalkan ulang otomatis saat aplikasi kembali aktif (`WidgetsBindingObserver.resumed`) dan saat terdeteksi jam dinding bergeser (pengecekan tiap 5 detik membandingkan jam dinding vs stopwatch monoton); semua perubahan data obat (tambah/ubah/hapus/tandai/batal) juga memakai antrean sinkronisasi ulang yang sama sehingga alarm selalu sesuai jam perangkat. Diuji di emulator dengan mengubah jam ke 12:59 lewat Settings lalu kembali ke aplikasi: alarm 13:00 terdaftar tepat (window=0) dan notifikasi "Waktunya minum obat 💊 — Vitamin A, 1 tablet" muncul pukul 13:00.
- Tipografi: seluruh teks aplikasi memakai font **Plus Jakarta Sans** (Jakarta Sans) yang dibundel lokal di `app/assets/fonts/` (Regular 400, Medium 500, SemiBold 600, Bold 700, ExtraBold 800 + lisensi OFL), diatur lewat `fontFamily: 'PlusJakartaSans'` di `theme.dart` dan dropdown satuan di `medicines.dart`.
- README & rilis: `README.md` berisi fitur, tangkapan layar (`docs/screenshots/`), cara build/test, dan link download APK di GitHub Releases (v1.0.0, `medisafe-v1.0.0.apk`, build `flutter build apk --release`).
- Perbaikan notifikasi v1.0.2: kanal notifikasi `medisafe_jadwal` ("Jadwal Minum Obat", importance high) kini dibuat eksplisit di `Notifikasi.init()` (sebelumnya channel baru dibuat saat notifikasi pertama tampil sehingga MediSafe belum muncul di Setelan → Notifikasi dan pengguna tidak bisa memverifikasi izin). Versi dinaikkan ke `1.0.2+3`. Uji E2E APK release di emulator: kanal langsung terbentuk saat app dibuka, jam diubah ke 12.57, tambah Vitamin A 3× sehari → alarm 13.00 exact, layar dikunci, notifikasi "Waktunya minum obat 💊 — Vitamin A, 1 tablet" muncul tepat 13.00 dengan ikon MediSafe (screenshot `.builder/logs/shade-e2e-release.png`). Data emulator direset bersih. Rilis v1.0.2 diunggah, README/PRD diperbarui.
- Perbaikan notifikasi di APK release (v1.0.1): di build release, resource shrinker membuang `drawable/ic_stat_medisafe` (hanya dirujuk lewat nama dari Dart) sehingga `Notifikasi.init()` gagal `invalid_icon` dan tidak ada pengingat yang dijadwalkan. Ditambahkan `app/android/app/src/main/res/raw/keep.xml` (`tools:keep="@drawable/ic_stat_medisafe"`), versi dinaikkan ke `1.0.1+2`. Diverifikasi: `resources.txt` menyatakan `ic_stat_medisafe reachable from keep xml file`; APK release di emulator memunculkan notifikasi probe + ikon, dan alur tambah obat mendaftarkan alarm exact (`window=0`). Rilis v1.0.1 diunggah ke GitHub, README/PRD diperbarui dengan link v1.0.1 + troubleshooting notifikasi HP.
- PRD diperbarui (`docs/PRD.md`) agar sesuai implementasi rilis 1.0.0: 3 tab (Jadwal, Obat, Riwayat), aturan bisnis & status jadwal, stok & kepatuhan, notifikasi exact alarm + sinkronisasi otomatis, skema sqflite v2 (`obat`/`jadwal`), tipografi Plus Jakarta Sans, ikon kustom, kriteria pengujian, serta link rilis/APK. Salinan di folder Downloads ikut diperbarui.
- Ikon aplikasi: ikon Flutter default diganti ikon kustom MediSafe (latar gradasi teal #0A5C5C→#128F8A, kapsul obat miring putih/mint dengan centang teal) dibuat via `tools/generate_icon.py`; tersedia legacy mipmap (mdpi–xxxhdpi), adaptive icon Android 8+ (`mipmap-anydpi-v26/ic_launcher.xml` + foreground per densitas), ikon notifikasi monokrom `ic_stat_medisafe`, dan nama launcher "MediSafe". Master ikon di `design/icon/medisafe_icon_1024.png`.

## Cara menjalankan
1. `cd app && flutter pub get && flutter run` (atau `flutter build apk --debug`, install APK).
2. Tambah obat lewat tombol + → tandai "Tandai Diminum" di Jadwal Hari Ini → pantau stok & skor di Riwayat.
3. E2E: `maestro --device emulator-5554 test .maestro/flows/<alur>.yaml`.
4. Dashboard: http://localhost:4001 (pm2 `builder-medisafe`; port 4000 dipakai dashboard CuanLog). Tampilan "Desain vs Hasil" sudah memakai 4 mockup baru di `design/png/`.

## Link hasil
Lihat dashboard tab Hasil & Promo: APK, screenshot Desain vs Hasil per layar (`.builder/artifacts/build/android/`).
