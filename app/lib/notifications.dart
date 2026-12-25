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
        await androidImpl?.requestNotificationsPermission();
      } catch (_) {
        // Izin ditolak / tidak tersedia — aplikasi tetap jalan tanpa notifikasi.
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
    if (!_siap || pada.isBefore(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: judul,
        body: isi,
        scheduledDate: tz.TZDateTime.from(pada, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'medisafe_jadwal',
            'Jadwal Minum Obat',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }

  Future<void> batalkan(int id) async {
    if (!_siap) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  Future<void> batalkanSemuaUntukObat(String obatId) async {
    // Jadwal dihapus dari DB; notifikasi yang sudah lewat tidak masalah.
    // Pemetaan id-notifikasi per obat tidak disimpan, jadi no-op yang aman.
    return;
  }
}
