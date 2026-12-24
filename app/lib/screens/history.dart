import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';

/// Tab Riwayat: "Riwayat & Kepatuhan" 1:1 dengan
/// `design/Riwayat & Kepatuhan.png`.
class LayarRiwayat extends ConsumerStatefulWidget {
  const LayarRiwayat({super.key});

  @override
  ConsumerState<LayarRiwayat> createState() => _LayarRiwayatState();
}

class _LayarRiwayatState extends ConsumerState<LayarRiwayat> {
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final fmtJam = DateFormat('HH:mm');
    final fmtTanggal = DateFormat('EEEE, d MMM yyyy', 'id');

    final due = state.jadwal
        .where((j) => sudahLewat(j.jadwalPada, sekarang))
        .toList();
    var tepat = 0;
    for (final j in due) {
      if (statusJadwal(
              jadwalPada: j.jadwalPada,
              ditandaiPada: j.ditandaiPada,
              sekarang: sekarang) ==
          'taken') {
        tepat++;
      }
    }
    final total = due.length;
    final terlewat = total - tepat;
    final persen = kepatuhan(diminumTepatWaktu: tepat, totalLewat: total);
    final persenTeks = total == 0 ? '–' : '${persen.round()}%';

    final tampil = due.where((j) {
      final s = statusJadwal(
        jadwalPada: j.jadwalPada,
        ditandaiPada: j.ditandaiPada,
        sekarang: sekarang,
      );
      switch (_filter) {
        case 'Tepat Waktu':
          return s == 'taken';
        case 'Terlewat':
          return s != 'taken';
        default:
          return true;
      }
    }).toList();

    final grup = <DateTime, List<Jadwal>>{};
    for (final j in tampil) {
      final tgl =
          DateTime(j.jadwalPada.year, j.jadwalPada.month, j.jadwalPada.day);
      grup.putIfAbsent(tgl, () => []).add(j);
    }
    final tanggalUrut = grup.keys.toList()..sort((a, b) => b.compareTo(a));
    for (final tgl in tanggalUrut) {
      grup[tgl]!.sort((a, b) => a.jadwalPada.compareTo(b.jadwalPada));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgSoft,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
            children: [
              const Text(
                'Riwayat & Kepatuhan',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: ink,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 16),
              // Hero teal: ring kepatuhan + ringkasan
              Container(
                padding:
                    const EdgeInsets.fromLTRB(24, 28, 20, 28),
                decoration: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 88,
                      height: 88,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 88,
                            height: 88,
                            child: CustomPaint(
                              painter: _RingPainter(
                                progress: total == 0 ? 0 : tepat / total,
                              ),
                            ),
                          ),
                          Text(
                            persenTeks,
                            key: const Key('skor-kepatuhan'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Tingkat Kepatuhan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dari $total jadwal terakhir',
                            style: const TextStyle(
                              color: Color(0xFFCBE7E4),
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _PillHero(
                                teks: '$tepat Diminum',
                                warna: successText,
                              ),
                              _PillHero(
                                teks: '$terlewat Terlewat',
                                warna: dangerText,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Filter riwayat
              Wrap(
                key: const Key('filter-riwayat'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in ['Semua', 'Tepat Waktu', 'Terlewat'])
                    Semantics(
                      button: true,
                      selected: _filter == f,
                      label: f,
                      child: GestureDetector(
                        key: Key('filter-riwayat-$f'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _filter = f),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: _filter == f ? teal : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _filter == f ? teal : line,
                            ),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: _filter == f
                                  ? Colors.white
                                  : chipNeutralText,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (tampil.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: kartuPutih(),
                    child: Text(
                      _filter == 'Semua'
                          ? 'Belum ada riwayat jadwal yang jatuh tempo.'
                          : 'Tidak ada riwayat pada filter ini.',
                      style:
                          const TextStyle(fontSize: 12.5, color: inkSoft),
                    ),
                  ),
                ),
              // Daftar riwayat per tanggal
              for (final tgl in tanggalUrut) ...[
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(2, 16, 2, 8),
                  child: Text(
                    fmtTanggal.format(tgl),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: inkSoft,
                    ),
                  ),
                ),
                for (final j in grup[tgl]!)
                  Builder(builder: (_) {
                    final status = statusJadwal(
                      jadwalPada: j.jadwalPada,
                      ditandaiPada: j.ditandaiPada,
                      sekarang: sekarang,
                    );
                    final onTime = status == 'taken';
                    String detail =
                        'Jadwal ${fmtJam.format(j.jadwalPada)}';
                    if (j.ditandaiPada != null) {
                      final kata =
                          status == 'late' ? 'Ditandai' : 'Diminum';
                      detail +=
                          ' · $kata ${fmtJam.format(j.ditandaiPada!)}';
                    } else if (status == 'missed') {
                      detail += ' · Tidak diminum';
                    }
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: kartuPutih(),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  j.namaObat,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  detail,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: inkSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: onTime ? successBg : dangerBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              onTime ? 'Tepat Waktu' : 'Terlewat',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color:
                                    onTime ? successText : dangerText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
              const SizedBox(height: 6),
              // Kartu Kepatuhan per Obat
              Container(
                padding: const EdgeInsets.all(16),
                decoration: kartuPutih(radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kepatuhan per Obat',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (state.obat.isEmpty)
                      const Text(
                        'Belum ada data obat.',
                        style: TextStyle(fontSize: 12.5, color: inkSoft),
                      )
                    else
                      for (final o in state.obat)
                        Builder(builder: (_) {
                          final (jt, tp) =
                              ctrl.kepatuhanObat(o.id, sekarang);
                          final rasio = jt == 0 ? 0.0 : tp / jt;
                          final p = kepatuhan(
                              diminumTepatWaktu: tp, totalLewat: jt);
                          final warna = rasio >= 0.999
                              ? greenBar
                              : (rasio >= 0.7 ? teal : warnIcon);
                          return Padding(
                            key: Key('stat-obat-${o.id}'),
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        o.nama,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF353838),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${p.round()}%',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: warna,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: rasio.clamp(0.0, 1.0),
                                    minHeight: 8,
                                    backgroundColor: chipNeutral,
                                    valueColor: AlwaysStoppedAnimation(warna),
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
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  const _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    final track = Paint()
      ..color = const Color(0xFF4A9292)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);
    final p = progress.clamp(0.0, 1.0);
    if (p > 0) {
      final arc = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * p,
        false,
        arc,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

class _PillHero extends StatelessWidget {
  final String teks;
  final Color warna;
  const _PillHero({required this.teks, required this.warna});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          teks,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: warna,
          ),
        ),
      );
}
