import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Jadwal 1:1 dengan `design/screens/jadwal.html`:
/// header navy + search, body putih rounded-28, 4 pil filter,
/// kartu per hari berisi baris-baris, kartu info aturan 2 jam.
class LayarJadwal extends ConsumerStatefulWidget {
  const LayarJadwal({super.key});
  @override
  ConsumerState<LayarJadwal> createState() => _JadwalState();
}

class _JadwalState extends ConsumerState<LayarJadwal> {
  String filter = 'Semua';
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = state.sekarang;

    final tampil = state.jadwal.where((j) {
      if (_cari.isNotEmpty &&
          !j.namaObat.toLowerCase().contains(_cari.toLowerCase())) {
        return false;
      }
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
    final hariUnik = state.jadwal
        .map((j) => DateTime(
            j.jadwalPada.year, j.jadwalPada.month, j.jadwalPada.day))
        .toSet();

    String labelHari(DateTime t) {
      final hariIni =
          DateTime(sekarang.year, sekarang.month, sekarang.day);
      final hariT = DateTime(t.year, t.month, t.day);
      final beda = hariT.difference(hariIni).inDays;
      final tgl = DateFormat('d MMM', 'id').format(t);
      if (beda == 0) return 'Hari ini — $tgl';
      if (beda == 1) return 'Besok — $tgl';
      return '${DateFormat('EEEE', 'id').format(t)}, $tgl';
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: navy,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header gelap (darktop)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Jadwal Minum Obat',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 5),
                    Text(
                      '${state.jadwal.length} jadwal • ${hariUnik.length} hari',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF9FB3C8)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 44,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.centerLeft,
                            child: TextField(
                              onChanged: (v) => setState(() => _cari = v),
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF0F1F33)),
                              decoration: const InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: 'Cari jadwal, obat...',
                                hintStyle: TextStyle(
                                    fontSize: 13, color: Color(0xFF0F1F33)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          alignment: Alignment.center,
                          child: const Text('⚙',
                              style:
                                  TextStyle(fontSize: 16, color: navy)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Body putih melengkung (radius 28 28 0 0)
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: bgSoft,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                    children: [
                      // 4 pil filter (seg)
                      Row(
                        key: const Key('filter-jadwal'),
                        children: [
                          for (final f in [
                            'Semua',
                            'Belum',
                            'Terlewat',
                            'Diminum'
                          ]) ...[
                            if (f != 'Semua') const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => filter = f),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 2),
                                  decoration: BoxDecoration(
                                    color: filter == f
                                        ? navy
                                        : Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(999),
                                    border: Border.all(
                                        color: filter == f
                                            ? navy
                                            : const Color(0xFFE5EAF1)),
                                  ),
                                  alignment: Alignment.center,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(f,
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: filter == f
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                            color: filter == f
                                                ? Colors.white
                                                : const Color(
                                                    0xFF0F1F33))),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (tampil.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: const Color(0xFFEEF2F7)),
                          ),
                          child: const Text(
                              'Tidak ada jadwal pada filter ini.'),
                        ),
                      // Kartu per hari
                      for (final e in grup.entries) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: const Color(0xFFEEF2F7)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x140D1B2E),
                                blurRadius: 24,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(labelHari(e.value.first.jadwalPada),
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F1628))),
                              const SizedBox(height: 8),
                              for (final j in e.value)
                                Builder(builder: (_) {
                                  final s = statusJadwal(
                                      jadwalPada: j.jadwalPada,
                                      ditandaiPada: j.ditandaiPada,
                                      sekarang: sekarang);
                                  final sudah = j.ditandaiPada != null;
                                  return Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      border: Border.all(
                                          color:
                                              const Color(0xFFE5EAF1)),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 52,
                                          child: Text(
                                              DateFormat('HH.mm').format(
                                                  j.jadwalPada),
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.w800,
                                                  color:
                                                      Color(0xFF0F1F33))),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(j.namaObat,
                                                  style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Color(
                                                          0xFF0F1F33))),
                                              const SizedBox(height: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 3),
                                                decoration: BoxDecoration(
                                                  color:
                                                      latarStatus(s),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20),
                                                ),
                                                child: Text(
                                                    labelStatus(s),
                                                    style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            warnaStatus(s))),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (sudah)
                                          Semantics(
                                            key: Key(
                                                'btn-undo-${j.id}'),
                                            label: 'Batal',
                                            button: true,
                                            container: true,
                                            excludeSemantics: true,
                                            onTap: () => ctrl
                                                .batalkanTandai(j.id),
                                            child: GestureDetector(
                                              onTap: () => ctrl
                                                  .batalkanTandai(j.id),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                    horizontal: 14,
                                                    vertical: 8),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                    0xFFEEF2F5),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        999),
                                              ),
                                              child: const Text('Batal',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Color(
                                                          0xFF0F1F33))),
                                              ),
                                            ),
                                          )
                                        else
                                          Semantics(
                                            key: Key(
                                                'btn-take-${j.id}'),
                                            label: 'Diminum',
                                            button: true,
                                            container: true,
                                            excludeSemantics: true,
                                            onTap: () => ctrl
                                                .tandaiDiminum(j.id),
                                            child: GestureDetector(
                                              onTap: () => ctrl
                                                  .tandaiDiminum(j.id),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                    horizontal: 14,
                                                    vertical: 8),
                                              decoration: BoxDecoration(
                                                color: navy,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        999),
                                              ),
                                              child: const Text(
                                                  'Diminum',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Colors.white)),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      ],
                      // Kartu info aturan (soft)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1F8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFEEF2F7)),
                        ),
                        child: const Text(
                          'Terlewat = lewat 2 jam tanpa ditandai • Tepat Waktu = ditandai ≤ 2 jam',
                          style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF7C8AA0),
                              height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
