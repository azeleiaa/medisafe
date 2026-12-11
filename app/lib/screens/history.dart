import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Riwayat 1:1 dengan `design/screens/riwayat.html`:
/// header terang (back + Kepatuhan + rating + hati), hero biru muda
/// berisi kartu putih + kapsul, 4 kotak stat, kartu Per Obat,
/// tombol navy "Unduh Laporan →".
class LayarRiwayat extends ConsumerWidget {
  const LayarRiwayat({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = state.sekarang;
    final persen = ctrl.kepatuhanKeseluruhan(sekarang);

    var jatuh = 0, tepat = 0;
    for (final j in state.jadwal) {
      if (!sudahLewat(j.jadwalPada, sekarang)) continue;
      jatuh++;
      if (statusJadwal(
              jadwalPada: j.jadwalPada,
              ditandaiPada: j.ditandaiPada,
              sekarang: sekarang) ==
          'taken') {
        tepat++;
      }
    }
    final rating =
        jatuh == 0 ? '–' : (tepat / jatuh * 5).toStringAsFixed(1);
    final jmlAman =
        state.obat.length - ctrl.obatStokMenipis().length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgSoft,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
            children: [
              // Header (greet): back + Kepatuhan + rating + hati
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/home'),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                              color: const Color(0xFFE5EAF1)),
                        ),
                        alignment: Alignment.center,
                        child: const Text('‹',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: navy)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Kepatuhan',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F1F33))),
                          Text('⭐ $rating • $tepat dari $jatuh jadwal',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7C8AA0))),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border:
                            Border.all(color: const Color(0xFFE5EAF1)),
                      ),
                      alignment: Alignment.center,
                      child: const Text('♡',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Hero biru muda berisi kartu putih + kapsul (heroimg)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFCFDEEC), Color(0xFF9FB8D2)],
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x140D1B2E),
                        blurRadius: 24,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text('Kepatuhan keseluruhan',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF7C8AA0))),
                                Text(
                                    '${persen.toStringAsFixed(0)}%',
                                    key: const Key('skor-kepatuhan'),
                                    style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0F1F33),
                                        height: 1.2)),
                                Text('$tepat dari $jatuh jadwal diminum',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF7C8AA0))),
                              ],
                            ),
                          ),
                          const _HeroCapsule(),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: jatuh == 0 ? 0 : tepat / jatuh,
                          minHeight: 8,
                          backgroundColor:
                              const Color(0xFFE5EAF1),
                          valueColor: const AlwaysStoppedAnimation(
                              Color(0xFF0E9384)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // 4 kotak stat
              Row(
                children: [
                  _StatBox(
                      ikon: '⏱️', label: 'Tepat waktu', nilai: '$tepat'),
                  const SizedBox(width: 8),
                  _StatBox(
                      ikon: '⚠️',
                      label: 'Terlewat',
                      nilai: '${jatuh - tepat}'),
                  const SizedBox(width: 8),
                  _StatBox(
                      ikon: '📦',
                      label: 'Stok aman',
                      nilai: '$jmlAman/${state.obat.length}'),
                  const SizedBox(width: 8),
                  const _StatBox(
                      ikon: '🔔', label: 'Notifikasi', nilai: 'Aktif'),
                ],
              ),
              const SizedBox(height: 12),
              // Kartu Per Obat
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: const Color(0xFFEEF2F7)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x140D1B2E),
                      blurRadius: 24,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Per Obat',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F1F33))),
                    for (final o in state.obat) ...[
                      Builder(builder: (_) {
                        final (jt, tp) =
                            ctrl.kepatuhanObat(o.id, sekarang);
                        final p = kepatuhan(
                            diminumTepatWaktu: tp, totalLewat: jt);
                        final namaPendek = o.nama.split(' ').first;
                        return Padding(
                          padding:
                              const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('$namaPendek — ${p.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F1F33))),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: jt == 0 ? 0 : tp / jt,
                                  minHeight: 8,
                                  backgroundColor:
                                      const Color(0xFFE5EAF1),
                                  valueColor:
                                      const AlwaysStoppedAnimation(
                                          Color(0xFF0E9384)),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$tp diminum • ${jt - tp} terlewat',
                                key: Key('stat-obat-${o.id}'),
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7C8AA0)),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    if (state.obat.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Belum ada data obat.',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF7C8AA0))),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Tombol Unduh Laporan →
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Laporan kepatuhan segera hadir.')),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Unduh Laporan →',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kapsul 3D pink-oranye (pill-art) di hero Riwayat.
class _HeroCapsule extends StatelessWidget {
  const _HeroCapsule();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 72,
        height: 72,
        child: Center(
          child: Transform.rotate(
            angle: -0.785398,
            child: Container(
              width: 33,
              height: 66,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF43F5E),
                    Color(0xFFE11D48),
                    Color(0xFFFBBF24),
                    Color(0xFFF59E0B),
                  ],
                  stops: [0.0, 0.5, 0.5, 1.0],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _StatBox extends StatelessWidget {
  final String ikon;
  final String label;
  final String nilai;
  const _StatBox(
      {required this.ikon, required this.label, required this.nilai});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEEF2F7)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140D1B2E),
                blurRadius: 24,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(ikon, style: const TextStyle(fontSize: 21, height: 1)),
              const SizedBox(height: 5),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF7C8AA0))),
              const SizedBox(height: 4),
              Text(nilai,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF7C8AA0),
                      height: 1.2)),
            ],
          ),
        ),
      );
}
