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
        body: nav,
        bottomNavigationBar: NavigationBar(
          selectedIndex: nav.currentIndex,
          onDestinationSelected: (i) => nav.goBranch(i),
          destinations: const [
            NavigationDestination(
              key: Key('nav-home'),
              icon: Icon(Icons.home_outlined,
                  semanticLabel: 'Beranda'),
              selectedIcon:
                  Icon(Icons.home, semanticLabel: 'Beranda'),
              label: 'Beranda',
            ),
            NavigationDestination(
              key: Key('nav-obat'),
              icon: Icon(Icons.medication_outlined,
                  semanticLabel: 'Obat'),
              selectedIcon:
                  Icon(Icons.medication, semanticLabel: 'Obat'),
              label: 'Obat',
            ),
            NavigationDestination(
              key: Key('nav-jadwal'),
              icon: Icon(Icons.calendar_month_outlined,
                  semanticLabel: 'Jadwal'),
              selectedIcon: Icon(Icons.calendar_month,
                  semanticLabel: 'Jadwal'),
              label: 'Jadwal',
            ),
            NavigationDestination(
              key: Key('nav-riwayat'),
              icon: Icon(Icons.bar_chart_outlined,
                  semanticLabel: 'Riwayat'),
              selectedIcon:
                  Icon(Icons.bar_chart, semanticLabel: 'Riwayat'),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/home',
              builder: (_, __) => const LayarBeranda()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/obat',
              builder: (_, __) => const LayarObat(),
              routes: [
                GoRoute(
                    path: 'tambah',
                    builder: (_, __) => const LayarFormObat()),
              ]),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/jadwal',
              builder: (_, __) => const LayarJadwal()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: '/riwayat',
              builder: (_, __) => const LayarRiwayat()),
        ]),
      ],
    ),
  ],
);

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
