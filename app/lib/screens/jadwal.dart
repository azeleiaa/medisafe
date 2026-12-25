import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';

/// Tab pertama: "Jadwal Hari Ini" 1:1 dengan `design/Beranda — Jadwal Hari Ini.png`.
class LayarJadwal extends ConsumerWidget {
  const LayarJadwal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final fmtTanggal = DateFormat('EEEE, d MMM yyyy', 'id');

    final hariIni = state.jadwal.where((j) {
      final a = j.jadwalPada;
      return a.year == sekarang.year &&
          a.month == sekarang.month &&
          a.day == sekarang.day;
    }).toList();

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
    final persen = kepatuhan(diminumTepatWaktu: tepat, totalLewat: jatuh);
    final teksKepatuhan = jatuh == 0 ? '–' : '${persen.round()}%';

    final menipis = ctrl.obatStokMenipis();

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
              // Header: tanggal + judul + pil kepatuhan
              Text(
                fmtTanggal.format(sekarang),
                style: const TextStyle(
                  fontSize: 13,
                  color: inkSoft,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Text(
                      'Jadwal Hari Ini',
                      key: Key('judul-jadwal-hari-ini'),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.15,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: tealSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle,
                            size: 15, color: teal),
                        const SizedBox(width: 5),
                        Text(
                          'Kepatuhan: $teksKepatuhan',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tealDeepText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Banner stok hampir habis
              if (menipis.isNotEmpty) ...[
                const SizedBox(height: 14),
                Builder(builder: (_) {
                  final o = menipis.first;
                  final sisa = sisaHariPenuh(
                    stok: o.stokSaatIni,
                    frekuensi: o.frekuensi,
                    dosisPerMinum: o.dosisPerMinum,
                  );
                  return Container(
                    key: const Key('banner-low-stock'),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: BoxDecoration(
                      color: warnBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: warnBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 22, color: warnIcon),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: warnText,
                                height: 1.35,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Stok Hampir Habis: ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text:
                                      '${o.nama} tersisa ${tampilDosis(o.stokSaatIni)} ${o.satuanDosis} (cukup $sisa hari lagi).',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          key: const Key('btn-lihat-stok'),
                          onTap: () => context.go('/obat'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: warnBorder),
                            ),
                            child: const Text(
                              'Lihat',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: warnText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              const SizedBox(height: 16),
              if (hariIni.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: kartuPutih(),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belum ada jadwal hari ini.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tekan tombol + untuk menambahkan obat dan membuat jadwal otomatis.',
                        style: TextStyle(fontSize: 12.5, color: inkSoft),
                      ),
                    ],
                  ),
                )
              else
                for (final j in hariIni) _ItemJadwal(jadwal: j),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemJadwal extends ConsumerWidget {
  final Jadwal jadwal;
  const _ItemJadwal({required this.jadwal});

  Future<void> _tandai(BuildContext context, WidgetRef ref) async {
    final ctrl = ref.read(mediSafeProvider.notifier);
    await ctrl.tandaiDiminum(jadwal.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${jadwal.namaObat} ditandai diminum'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Batal',
            onPressed: () => ctrl.batalkanTandai(jadwal.id),
          ),
        ),
      );
  }

  Future<void> _batal(BuildContext context, WidgetRef ref) async {
    final ctrl = ref.read(mediSafeProvider.notifier);
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan tandai?'),
        content: Text(
            'Status ${jadwal.namaObat} dikembalikan ke Belum Diminum dan stok bertambah.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tutup'),
          ),
          TextButton(
            key: const Key('btn-konfirmasi-batal'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Batalkan Tandai'),
          ),
        ],
      ),
    );
    if (ya == true) await ctrl.batalkanTandai(jadwal.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final fmtJam = DateFormat('HH:mm');

    Jadwal j = jadwal;
    for (final e in state.jadwal) {
      if (e.id == jadwal.id) {
        j = e;
        break;
      }
    }

    final status = statusJadwal(
      jadwalPada: j.jadwalPada,
      ditandaiPada: j.ditandaiPada,
      sekarang: sekarang,
    );
    final sudah = j.ditandaiPada != null;
    final aktif = status == 'pending' && !sekarang.isBefore(j.jadwalPada);
    final o = ctrl.obatDariId(j.obatId);
    final satuan = o?.satuanDosis ?? 'tablet';
    final dosis = '${tampilDosis(j.dosis)} $satuan';

    String sub = dosis;
    if (status == 'missed') {
      sub = '$dosis · Lewat batas 2 jam';
    } else if (status == 'late' && j.ditandaiPada != null) {
      sub = '$dosis · Ditandai ${fmtJam.format(j.ditandaiPada!)}';
    }

    final tombolTandai = Semantics(
      button: true,
      container: true,
      label: 'Tandai Diminum',
      excludeSemantics: true,
      onTap: () => _tandai(context, ref),
      child: GestureDetector(
        key: Key('btn-take-${j.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _tandai(context, ref),
        child: Container(
          height: 44,
          width: double.infinity,
          decoration: BoxDecoration(
            color: teal,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_outline, size: 18, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Tandai Diminum',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final Widget kartu;
    if (aktif) {
      final batas = j.jadwalPada.add(const Duration(minutes: batasTerlambatMenit));
      kartu = Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: teal, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.namaObat,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ink,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dosis,
                        style: const TextStyle(
                            fontSize: 12.5, color: inkSoft),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const _ChipStatus(
                  teks: 'Aktif Sekarang',
                  bg: tealSoft,
                  fg: teal,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Batas tepat waktu: ${fmtJam.format(batas)}',
              style: const TextStyle(fontSize: 12.5, color: inkSoft),
            ),
            const SizedBox(height: 14),
            tombolTandai,
          ],
        ),
      );
    } else {
      final chip = switch (status) {
        'taken' => const _ChipStatus(
            teks: 'Tepat Waktu',
            bg: successBg,
            fg: successText,
            icon: Icons.check_circle,
          ),
        'late' || 'missed' => const _ChipStatus(
            teks: 'Terlewat',
            bg: dangerBg,
            fg: dangerText,
            icon: Icons.cancel,
          ),
        _ => const _ChipStatus(
            teks: 'Belum Diminum',
            bg: chipNeutral,
            fg: chipNeutralText,
          ),
      };

      final isi = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: kartuPutih(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        j.namaObat,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ink,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sub,
                        style: const TextStyle(fontSize: 12.5, color: inkSoft),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                chip,
              ],
            ),
            if (!sudah) ...[
              const SizedBox(height: 12),
              tombolTandai,
            ],
          ],
        ),
      );

      if (sudah) {
        kartu = Semantics(
          button: true,
          child: GestureDetector(
            key: Key('btn-undo-${j.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _batal(context, ref),
            child: isi,
          ),
        );
      } else {
        kartu = isi;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                fmtJam.format(j.jadwalPada),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
          ),
          Expanded(child: kartu),
        ],
      ),
    );
  }
}

class _ChipStatus extends StatelessWidget {
  final String teks;
  final Color bg;
  final Color fg;
  final IconData? icon;
  const _ChipStatus({
    required this.teks,
    required this.bg,
    required this.fg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 4),
            ],
            Text(
              teks,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      );
}
