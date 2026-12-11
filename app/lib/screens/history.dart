import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../providers.dart';

/// Riwayat + statistik kepatuhan keseluruhan & per obat.
class LayarRiwayat extends ConsumerWidget {
  const LayarRiwayat({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final persen = ctrl.kepatuhanKeseluruhan(sekarang);

    var jatuh = 0, tepat = 0;
    for (final j in state.jadwal) {
      if (!sudahLewat(j.jadwalPada, sekarang)) continue;
      jatuh++;
      if (statusJadwal(
              jadwalPada: j.jadwalPada,
              ditandaiPada: j.ditandaiPada,
              sekarang: sekarang) ==
          'taken') tepat++;
    }

    final riwayat = state.jadwal
        .where((j) => j.ditandaiPada != null)
        .toList()
      ..sort((a, b) => b.ditandaiPada!.compareTo(a.ditandaiPada!));

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat & Statistik')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1C3553), Color(0xFF2C4E7A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Kepatuhan keseluruhan',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          Text('${persen.toStringAsFixed(0)}%',
                              key: const Key('skor-kepatuhan'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold)),
                          Text('$tepat dari $jatuh jadwal diminum',
                              style: const TextStyle(
                                  color: Color(0xFFCBD5E1), fontSize: 12)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: jatuh == 0 ? 0 : tepat / jatuh,
                              minHeight: 8,
                              backgroundColor: Colors.white24,
                              color: const Color(0xFF0E9384),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Ilustrasi kapsul ala desain
                    Transform.rotate(
                      angle: -0.5,
                      child: Container(
                        width: 68,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFBD9A8),
                              Color(0xFFFBD9A8),
                              Color(0xFFE11D48),
                              Color(0xFFE11D48),
                            ],
                            stops: [0.0, 0.5, 0.5, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final o in state.obat)
            Builder(builder: (_) {
              final (jt, tp) = ctrl.kepatuhanObat(o.id, sekarang);
              final p = kepatuhan(diminumTepatWaktu: tp, totalLewat: jt);
              return Card(
                child: ListTile(
                  title: Text(o.nama),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: jt == 0 ? 0 : tp / jt,
                          minHeight: 6,
                        ),
                      ),
                      Text(
                        jt == 0
                            ? 'Belum ada jadwal yang lewat'
                            : '${p.toStringAsFixed(0)}% • $tp diminum • ${jt - tp} terlewat',
                        key: Key('stat-obat-${o.id}'),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 8),
          const Text('Terakhir diminum / terlewat',
              style: TextStyle(fontWeight: FontWeight.bold)),
          for (final j in riwayat.take(10))
            ListTile(
              dense: true,
              leading: const Text('💊'),
              title: Text(j.namaObat),
              subtitle: Text(DateFormat('d MMM HH.mm', 'id')
                  .format(j.ditandaiPada ?? j.jadwalPada)),
              trailing: const Text('✅',
                  semanticsLabel: 'Sudah diminum'),
            ),
        ],
      ),
    );
  }
}
