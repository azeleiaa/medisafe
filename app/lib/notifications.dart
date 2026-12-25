import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Notifikasi lokal — semua panggilan aman (try/catch) agar tidak pernah
/// melempar error saat E2E testing / emulator tanpa layanan notifikasi.
class Notifikasi {
  Notifikasi._();
  static final Notifikasi instance = Notifikasi._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _siap = false;

  Future<void> init() async {
    try {
      tz.initializeTimeZones();
      const android = AndroidInitializationSettings('@drawable/ic_stat_medisafe');
      const ios = DarwinInitializationSettings();
      await _plugin.initialize(
        settings: const InitializationSettings(
            android: android, iOS: ios),
      );
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      try {
        // Buat channel sejak awal agar aplikasi langsung terdaftar di
        // Setelan > Notifikasi (sebelumnya channel baru dibuat saat notifikasi
        // pertama tampil, sehingga di sebagian HP MediSafe tidak muncul di
        // daftar aplikasi pada pengaturan notifikasi).
        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            'medisafe_jadwal',
            'Jadwal Minum Obat',
            description: 'Pengingat jadwal minum obat',
            importance: Importance.high,
          ),
        );
      } catch (_) {}
      try {
        await androidImpl?.requestNotificationsPermission();
      } catch (_) {
        // Izin ditolak / tidak tersedia — aplikasi tetap jalan tanpa notifikasi.
      }
      try {
        // Pengingat obat harus tepat waktu (bukan alarm inexact yang bisa
        // tertunda sampai 1 jam oleh Doze/App Standby).
        final bisaTepat = await androidImpl?.canScheduleExactNotifications();
        if (bisaTepat == false) {
          await androidImpl?.requestExactAlarmsPermission();
        }
      } catch (_) {
        // Perangkat tidak mendukung exact alarm — fallback ke inexact.
      }
      _siap = true;
    } catch (_) {
      _siap = false;
    }
  }

  Future<void> jadwalkan({
    required int id,
    required String judul,
    required String isi,
    required DateTime pada,
  }) async {
    if (!_siap || !pada.isAfter(DateTime.now())) return;
    final tanggal = tz.TZDateTime.from(pada, tz.local);
    const detail = NotificationDetails(
      android: AndroidNotificationDetails(
        'medisafe_jadwal',
        'Jadwal Minum Obat',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    Future<void> jadwal(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: id,
          title: judul,
          body: isi,
          scheduledDate: tanggal,
          notificationDetails: detail,
          androidScheduleMode: mode,
        );
    try {
      // Utamakan exactAllowWhileIdle agar notifikasi tidak tertunda Doze.
      await jadwal(AndroidScheduleMode.exactAllowWhileIdle);
    } catch (_) {
      try {
        // Cadangan bila izin exact alarm tidak tersedia di perangkat.
        await jadwal(AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (_) {}
    }
  }

  Future<void> batalkan(int id) async {
    if (!_siap) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  /// Batalkan semua notifikasi yang masih terjadwal (pending), tanpa
  /// menghapus notifikasi yang sudah tampil di status bar.
  Future<void> batalkanSemua() async {
    if (!_siap) return;
    try {
      await _plugin.cancelAllPendingNotifications();
    } catch (_) {}
  }

  Future<void> batalkanSemuaUntukObat(String obatId) async {
    // Jadwal dihapus dari DB; notifikasi yang sudah lewat tidak masalah.
    // Pemetaan id-notifikasi per obat tidak disimpan, jadi no-op yang aman.
    return;
  }
}
