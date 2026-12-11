import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'notifications.dart';
import 'screens/history.dart';
import 'screens/home.dart';
import 'screens/medicines.dart';
import 'screens/schedules.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id');
  try {
    await Notifikasi.instance.init();
  } catch (_) {}
  runApp(const ProviderScope(child: MediSafeApp()));
}

/// Waktu tekan tombol kembali terakhir (untuk konfirmasi keluar ganda).
DateTime? _terakhirTekanKembali;

final _router = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, nav) {
        // Hanya intersepsi back di root tiap tab. Rute dalam (mis. form
        // tambah obat) dan dialog tetap memakai perilaku kembali normal.
        final diRootTab = state.uri.path == '/home' ||
            state.uri.path == '/obat' ||
            state.uri.path == '/jadwal' ||
            state.uri.path == '/riwayat';
        return PopScope(
          canPop: !diRootTab,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            if (nav.currentIndex != 0) {
              // Dari tab lain -> kembali ke Beranda, bukan keluar aplikasi.
              nav.goBranch(0);
            } else {
              // Di Beranda -> tekan 2x untuk keluar.
              final kini = DateTime.now();
              if (_terakhirTekanKembali == null ||
                  kini.difference(_terakhirTekanKembali!) >
                      const Duration(seconds: 2)) {
                _terakhirTekanKembali = kini;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tekan sekali lagi untuk keluar'),
                    duration: Duration(seconds: 2),
                  ),
                );
              } else {
                SystemNavigator.pop();
              }
            }
          },
          child: Scaffold(
            backgroundColor: bgSoft,
            extendBody: true,
            body: nav,
            bottomNavigationBar: _PillNav(nav: nav),
          ),
        );
      },
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/home',
              builder: (c, s) => const LayarBeranda()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/obat',
              builder: (c, s) => const LayarObat(),
              routes: [
                GoRoute(
                    path: 'tambah',
                    builder: (c, s) => const LayarFormObat()),
              ]),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/jadwal',
              builder: (c, s) => const LayarJadwal()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/riwayat',
              builder: (c, s) => const LayarRiwayat()),
        ]),
      ],
    ),
  ],
);

enum _NavKind { home, obat, jadwal, riwayat }

/// Bottom nav pil navy ala plan design: ikon SVG garis simple di atas,
/// label di bawah, tab aktif = pil putih.
class _PillNav extends StatelessWidget {
  final StatefulNavigationShell nav;
  const _PillNav({required this.nav});

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
          child: Container(
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                _Tab(
                    key: const Key('nav-home'),
                    kind: _NavKind.home,
                    label: 'Beranda',
                    aktif: nav.currentIndex == 0,
                    onTap: () => nav.goBranch(0)),
                _Tab(
                    key: const Key('nav-obat'),
                    kind: _NavKind.obat,
                    label: 'Obat',
                    aktif: nav.currentIndex == 1,
                    onTap: () => nav.goBranch(1)),
                _Tab(
                    key: const Key('nav-jadwal'),
                    kind: _NavKind.jadwal,
                    label: 'Jadwal',
                    aktif: nav.currentIndex == 2,
                    onTap: () => nav.goBranch(2)),
                _Tab(
                    key: const Key('nav-riwayat'),
                    kind: _NavKind.riwayat,
                    label: 'Riwayat',
                    aktif: nav.currentIndex == 3,
                    onTap: () => nav.goBranch(3)),
              ],
            ),
          ),
        ),
      );
}

class _Tab extends StatelessWidget {
  final _NavKind kind;
  final String label;
  final bool aktif;
  final VoidCallback onTap;
  const _Tab({
    super.key,
    required this.kind,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = aktif ? navy : const Color(0xFF8EA0BC);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.only(top: 7, bottom: 6),
          decoration: BoxDecoration(
            color: aktif ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 21,
                height: 21,
                child: CustomPaint(
                  painter: _NavSvgPainter(kind: kind, color: color),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  height: 1,
                  color: color,
                  fontWeight: aktif ? FontWeight.w800 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Menggambar persis path SVG 24x24 yang ada di `design/screens/*.html`.
class _NavSvgPainter extends CustomPainter {
  final _NavKind kind;
  final Color color;
  const _NavSvgPainter({required this.kind, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case _NavKind.home:
        final roof = Path()
          ..moveTo(3, 10.5)
          ..lineTo(12, 3)
          ..lineTo(21, 10.5);
        final body = Path()
          ..moveTo(5, 9.5)
          ..lineTo(5, 20)
          ..lineTo(10, 20)
          ..lineTo(10, 14)
          ..lineTo(14, 14)
          ..lineTo(14, 20)
          ..lineTo(19, 20)
          ..lineTo(19, 9.5);
        canvas.drawPath(roof, p);
        canvas.drawPath(body, p);
      case _NavKind.obat:
        // Kapsul miring 45 derajat dengan garis tengah
        canvas.save();
        canvas.translate(12, 12);
        canvas.rotate(-0.785398); // -45 deg
        final rrect = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4.8, -9.8, 9.6, 19.6),
          const Radius.circular(4.8),
        );
        canvas.drawRRect(rrect, p);
        canvas.drawLine(const Offset(-4.8, 0), const Offset(4.8, 0), p);
        canvas.restore();
      case _NavKind.jadwal:
        final rect = RRect.fromRectAndRadius(
          const Rect.fromLTWH(3, 5, 18, 16),
          const Radius.circular(3),
        );
        canvas.drawRRect(rect, p);
        canvas.drawLine(const Offset(3, 10), const Offset(21, 10), p);
        canvas.drawLine(const Offset(8, 3), const Offset(8, 7), p);
        canvas.drawLine(const Offset(16, 3), const Offset(16, 7), p);
      case _NavKind.riwayat:
        canvas.drawLine(const Offset(4, 20), const Offset(20, 20), p);
        canvas.drawLine(const Offset(6, 20), const Offset(6, 14), p);
        canvas.drawLine(const Offset(11, 20), const Offset(11, 6), p);
        canvas.drawLine(const Offset(16, 20), const Offset(16, 11), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NavSvgPainter old) =>
      old.kind != kind || old.color != color;
}

class MediSafeApp extends StatelessWidget {
  const MediSafeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'MediSafe',
        theme: temaMediSafe(),
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      );
}
