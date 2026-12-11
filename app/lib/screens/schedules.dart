import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Seluruh jadwal, dikelompokkan per hari + filter status.
class LayarJadwal extends ConsumerStatefulWidget {
  const LayarJadwal({super.key});
  @override
  ConsumerState<LayarJadwal> createState() => _JadwalState();
}

class _JadwalState extends ConsumerState<LayarJadwal> {
  String filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final fmtHari = DateFormat('EEEE, d MMM', 'id');

    final tampil = state.jadwal.where((j) {
      final s = statusJadwal(
          jadwalPada: j.jadwalPada,
          ditandaiPada: j.ditandaiPada,
          sekarang: sekarang);
      switch (filter) {
        case 'Belum':
          return s == 'pending';
        case 'Terlewat':
          return s == 'missed' || s == 'late';
        case 'Diminum':
          return s == 'taken';
        default:
          return true;
      }
    }).toList();

    final grup = <String, List<dynamic>>{};
    for (final j in tampil) {
      final k =
          '${j.jadwalPada.year}-${j.jadwalPada.month}-${j.jadwalPada.day}';
      grup.putIfAbsent(k, () => []).add(j);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Minum Obat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SegmentedButton<String>(
              key: const Key('filter-jadwal'),
              segments: const [
                ButtonSegment(value: 'Semua', label: Text('Semua')),
                ButtonSegment(value: 'Belum', label: Text('Belum')),
                ButtonSegment(value: 'Terlewat', label: Text('Terlewat')),
                ButtonSegment(value: 'Diminum', label: Text('Diminum')),
              ],
              selected: {filter},
              onSelectionChanged: (s) => setState(() => filter = s.first),
            ),
          ),
          Expanded(
            child: tampil.isEmpty
                ? const Center(child: Text('Tidak ada jadwal pada filter ini.'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                    children: [
                      for (final e in grup.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 4),
                          child: Text(fmtHari.format(e.value.first.jadwalPada),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        for (final j in e.value)
                          Builder(builder: (_) {
                            final s = statusJadwal(
                                jadwalPada: j.jadwalPada,
                                ditandaiPada: j.ditandaiPada,
                                sekarang: sekarang);
                            final sudah = j.ditandaiPada != null;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFFE5EAF1)),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                      DateFormat('HH.mm')
                                          .format(j.jadwalPada),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(j.namaObat,
                                            style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.w600)),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 3),
                                          decoration: BoxDecoration(
                                            color: latarStatus(s),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(labelStatus(s),
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  color: warnaStatus(s))),
                                        ),
                                      ],
                                    ),
                                  ),
                                  sudah
                                      ? FilledButton.tonal(
                                          key: Key('btn-undo-${j.id}'),
                                          onPressed: () =>
                                              ctrl.batalkanTandai(j.id),
                                          child: const Text('Batal'),
                                        )
                                      : FilledButton(
                                          key: Key('btn-take-${j.id}'),
                                          onPressed: () =>
                                              ctrl.tandaiDiminum(j.id),
                                          child: const Text('Diminum'),
                                        ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
