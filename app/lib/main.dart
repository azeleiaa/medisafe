import 'package:flutter/material.dart';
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
  // Notifikasi best-effort: tidak boleh menggagalkan startup (penting utk E2E).
  try {
    await Notifikasi.instance.init();
  } catch (_) {}
  runApp(const ProviderScope(child: MediSafeApp()));
}

final _router = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, nav) => Scaffold(
        backgroundColor: bgSoft,
        body: nav,
        bottomNavigationBar: _PillNav(nav: nav),
      ),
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

/// Bottom nav pil navy ala desain: ikon garis di atas, label di bawah,
/// tab aktif = pil putih. Ikon Material (bukan emoji).
class _PillNav extends StatelessWidget {
  final StatefulNavigationShell nav;
  const _PillNav({required this.nav});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
        child: Container(
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: [
              _Tab(
                  key: const Key('nav-home'),
                  ikon: Icons.home_outlined,
                  ikonAktif: Icons.home,
                  label: 'Beranda',
                  aktif: nav.currentIndex == 0,
                  onTap: () => nav.goBranch(0)),
              _Tab(
                  key: const Key('nav-obat'),
                  ikon: Icons.medication_outlined,
                  ikonAktif: Icons.medication,
                  label: 'Obat',
                  aktif: nav.currentIndex == 1,
                  onTap: () => nav.goBranch(1)),
              _Tab(
                  key: const Key('nav-jadwal'),
                  ikon: Icons.calendar_month_outlined,
                  ikonAktif: Icons.calendar_month,
                  label: 'Jadwal',
                  aktif: nav.currentIndex == 2,
                  onTap: () => nav.goBranch(2)),
              _Tab(
                  key: const Key('nav-riwayat'),
                  ikon: Icons.bar_chart_outlined,
                  ikonAktif: Icons.bar_chart,
                  label: 'Riwayat',
                  aktif: nav.currentIndex == 3,
                  onTap: () => nav.goBranch(3)),
            ],
          ),
        ),
      );
}

class _Tab extends StatelessWidget {
  final IconData ikon;
  final IconData ikonAktif;
  final String label;
  final bool aktif;
  final VoidCallback onTap;
  const _Tab(
      {super.key,
      required this.ikon,
      required this.ikonAktif,
      required this.label,
      required this.aktif,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              color: aktif ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(ikonAktifIf(aktif),
                    size: 21,
                    color: aktif ? navy : const Color(0xFF8EA0BC)),
                const SizedBox(height: 3),
                Text(label,
                    style: TextStyle(
                        fontSize: 10,
                        height: 1,
                        color: aktif ? navy : const Color(0xFF8EA0BC),
                        fontWeight:
                            aktif ? FontWeight.w800 : FontWeight.w400)),
              ],
            ),
          ),
        ),
      );

  IconData ikonAktifIf(bool a) => a ? ikonAktif : ikon;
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
