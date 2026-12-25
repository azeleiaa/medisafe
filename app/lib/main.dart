import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'notifications.dart';
import 'providers.dart';
import 'screens/history.dart';
import 'screens/jadwal.dart';
import 'screens/medicines.dart';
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
  initialLocation: '/jadwal',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, nav) {
        final path = state.uri.path;
        // Tab utama (tanpa rute dalam seperti form tambah/ubah obat).
        final diRootTab =
            path == '/jadwal' || path == '/obat' || path == '/riwayat';
        return PopScope(
          canPop: !diRootTab,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (nav.currentIndex != 0) {
              // Dari tab lain -> kembali ke Jadwal, bukan keluar aplikasi.
              nav.goBranch(0);
              return;
            }
            // Di tab Jadwal -> tekan 2x untuk keluar.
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
          },
          child: Scaffold(
            backgroundColor: bgSoft,
            body: nav,
            bottomNavigationBar: diRootTab ? _BottomNav(nav: nav) : null,
            floatingActionButton: diRootTab
                ? Semantics(
                    button: true,
                    label: 'Tambah Obat',
                    container: true,
                    excludeSemantics: true,
                    onTap: () => context.go('/obat/tambah'),
                    child: FloatingActionButton(
                      key: const Key('btn-tambah-obat'),
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shape: const CircleBorder(),
                      onPressed: () => context.go('/obat/tambah'),
                      child: const Icon(Icons.add, size: 28),
                    ),
                  )
                : null,
            floatingActionButtonLocation:
                FloatingActionButtonLocation.endFloat,
          ),
        );
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/jadwal',
              builder: (c, s) => const LayarJadwal(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/obat',
              builder: (c, s) => const LayarObat(),
              routes: [
                GoRoute(
                  path: 'tambah',
                  builder: (c, s) => const LayarFormObat(),
                ),
                GoRoute(
                  path: 'ubah/:id',
                  builder: (c, s) =>
                      LayarFormObat(obatId: s.pathParameters['id']),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/riwayat',
              builder: (c, s) => const LayarRiwayat(),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Bottom nav putih 3 tab (Jadwal, Obat, Riwayat) sesuai desain baru.
class _BottomNav extends StatelessWidget {
  final StatefulNavigationShell nav;
  const _BottomNav({required this.nav});

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _NavItem(
                  key: const Key('nav-jadwal'),
                  icon: Icons.calendar_today_outlined,
                  label: 'Jadwal',
                  aktif: nav.currentIndex == 0,
                  onTap: () => nav.goBranch(0),
                ),
                _NavItem(
                  key: const Key('nav-obat'),
                  icon: Icons.medication_outlined,
                  label: 'Obat',
                  aktif: nav.currentIndex == 1,
                  onTap: () => nav.goBranch(1),
                ),
                _NavItem(
                  key: const Key('nav-riwayat'),
                  icon: Icons.history,
                  label: 'Riwayat',
                  aktif: nav.currentIndex == 2,
                  onTap: () => nav.goBranch(2),
                ),
              ],
            ),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool aktif;
  final VoidCallback onTap;
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = aktif ? teal : inkSoft;
    return Expanded(
      child: Semantics(
        button: true,
        selected: aktif,
        label: label,
        container: true,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.1,
                  color: color,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MediSafeApp extends ConsumerStatefulWidget {
  const MediSafeApp({super.key});
  @override
  ConsumerState<MediSafeApp> createState() => _MediSafeAppState();
}

class _MediSafeAppState extends ConsumerState<MediSafeApp>
    with WidgetsBindingObserver {
  Timer? _timerJam;
  final _mono = Stopwatch()..start();
  Duration _monoTerakhir = Duration.zero;
  DateTime _wallTerakhir = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Pengingat harus ikut menyesuaikan bila jam perangkat diubah manual.
    // Timer tidak dijalankan di widget test agar tidak ada timer menggantung.
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      _timerJam = Timer.periodic(const Duration(seconds: 5), (_) {
        _cekPergeseranJam();
      });
    }
  }

  @override
  void dispose() {
    _timerJam?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resetPatokanWaktu();
      _sinkronUlang();
    }
  }

  void _resetPatokanWaktu() {
    _monoTerakhir = _mono.elapsed;
    _wallTerakhir = DateTime.now();
  }

  void _cekPergeseranJam() {
    final mono = _mono.elapsed;
    final wall = DateTime.now();
    final deltaMono = mono - _monoTerakhir;
    final deltaWall = wall.difference(_wallTerakhir);
    _monoTerakhir = mono;
    _wallTerakhir = wall;
    // Selisih jam dinding vs stopwatch menandakan jam perangkat digeser.
    if ((deltaWall - deltaMono).abs() > const Duration(seconds: 2)) {
      _sinkronUlang();
    }
  }

  void _sinkronUlang() {
    try {
      ref.read(mediSafeProvider.notifier).sinkronkanNotifikasi();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'MediSafe',
        theme: temaMediSafe(),
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      );
}
