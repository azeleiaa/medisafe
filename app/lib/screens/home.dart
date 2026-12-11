import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Beranda ala desain: sapaan + hero navy gradasi + ringkasan
/// + akses cepat + jadwal hari ini.
class LayarBeranda extends ConsumerWidget {
  const LayarBeranda({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final fmtJam = DateFormat('HH.mm');

    final hariIni = state.jadwal.where((j) {
      final a = j.jadwalPada;
      return a.year == sekarang.year &&
          a.month == sekarang.month &&
          a.day == sekarang.day;
    }).toList();

    final berikutnya = state.jadwal
        .where((j) =>
            j.ditandaiPada == null && !j.jadwalPada.isBefore(sekarang))
        .toList();
    final jadwalDepan = berikutnya.isEmpty ? null : berikutnya.first;
    String labelHari(DateTime t) {
      final hariIni0 = DateTime(sekarang.year, sekarang.month, sekarang.day);
      final hariT = DateTime(t.year, t.month, t.day);
      final beda = hariT.difference(hariIni0).inDays;
      if (beda == 0) return 'Hari ini';
      if (beda == 1) return 'Besok';
      return DateFormat('d MMM', 'id').format(t);
    }
    final satuanDepan = jadwalDepan == null
        ? 'tablet'
        : (ctrl.obatDariId(jadwalDepan.obatId)?.satuanDosis ?? 'tablet');
    final menipis = ctrl.obatStokMenipis();
    final semuaSisa = state.obat
        .map((o) => sisaHariPenuh(
            stok: o.stokSaatIni,
            frekuensi: o.frekuensi,
            dosisPerMinum: o.dosisPerMinum))
        .toList();
    final minSisa = semuaSisa.isEmpty
        ? null
        : semuaSisa.reduce((a, b) => a < b ? a : b);
    final nilaiStok = minSisa == null ? 'Aman' : '$minSisa hr';
    final warnStok = minSisa != null && minSisa <= 2;
    final tepatHariIni = hariIni
        .where((j) =>
            statusJadwal(
                jadwalPada: j.jadwalPada,
                ditandaiPada: j.ditandaiPada,
                sekarang: sekarang) ==
            'taken')
        .length;
    final persenHariIni = hariIni.isEmpty
        ? 0.0
        : kepatuhan(diminumTepatWaktu: tepatHariIni, totalLewat: hariIni.length);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
      backgroundColor: bgSoft,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
          children: [
            // Sapaan
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFF6C9A0), Color(0xFFE8937C)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text('👩', style: TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Selamat pagi,',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('Bu Sari',
                          key: Key('greeting-nama'),
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE5EAF1)),
                  ),
                  child: const Icon(Icons.notifications_outlined, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Hero jadwal berikutnya
            if (berikutnya.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, navy2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Jadwal Berikutnya',
                              style: TextStyle(
                                  color: Color(0xFF9FB3C8), fontSize: 12)),
                          Text(fmtJam.format(berikutnya.first.jadwalPada),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  height: 1.3)),
                          Text(
                              '${berikutnya.first.namaObat} • ${tampilDosis(berikutnya.first.dosis)} $satuanDepan',
                              style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12,
                                  height: 1.7)),
                          Text(
                              '${labelHari(berikutnya.first.jadwalPada)}, sesudah makan',
                              style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12,
                                  height: 1.7)),
                        ],
                      ),
                    ),
                    const Text('💊', style: TextStyle(fontSize: 56)),
                  ],
                ),
              ),
            if (menipis.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                key: const Key('banner-low-stock'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Text(
                  '⚠️ Stok menipis: ${menipis.map((o) => '${o.nama} (sisa ${sisaHariPenuh(stok: o.stokSaatIni, frekuensi: o.frekuensi, dosisPerMinum: o.dosisPerMinum)} hari)').join(', ')}. Segera beli lagi!',
                  style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      height: 1.6),
                ),
              ),
            ],
            const SizedBox(height: 12),
            // Ringkasan
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: navy.withValues(alpha: 0.07),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Ringkasan Obat',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Text('Minggu ini',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Stat(
                          nilai: '${persenHariIni.toStringAsFixed(0)}%',
                          label: 'Tepat waktu'),
                      _Stat(
                          nilai: '${hariIni.length}',
                          label: 'Jadwal hari ini'),
                      _Stat(
                          nilai: nilaiStok,
                          label: 'Sisa stok min.',
                          warna: warnStok ? const Color(0xFFDC2626) : null),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('Akses Cepat',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                    child: _Aksi(
                        Icons.add,
                        const Color(0xFF0E9384),
                        'Tambah Obat',
                        () => context.go('/obat/tambah'))),
                const SizedBox(width: 8),
                Expanded(
                    child: _Aksi(Icons.calendar_month_outlined,
                        const Color(0xFF2563EB), 'Jadwal',
                        () => context.go('/jadwal'))),
                const SizedBox(width: 8),
                Expanded(
                    child: _Aksi(Icons.bar_chart,
                        const Color(0xFF0E9384), 'Riwayat',
                        () => context.go('/riwayat'))),
                const SizedBox(width: 8),
                Expanded(
                    child: _Aksi(Icons.inventory_2_outlined,
                        const Color(0xFFB45309), 'Stok',
                        () => context.go('/obat'))),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Jadwal Hari Ini',
                key: Key('judul-jadwal-hari-ini'),
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            if (hariIni.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5EAF1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                        'Belum ada jadwal hari ini. Tambahkan obat dulu yuk!'),
                    const SizedBox(height: 10),
                    FilledButton(
                      key: const Key('btn-demo-home'),
                      onPressed: () => ctrl.muatDataContoh(),
                      child: const Text('Muat Data Contoh'),
                    ),
                  ],
                ),
              ),
            for (final j in hariIni) _KartuJadwal(jadwalId: j.id),
          ],
        ),
      ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String nilai;
  final String label;
  final Color? warna;
  const _Stat({required this.nilai, required this.label, this.warna});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(nilai,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                    color: warna)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: Colors.grey, height: 1.3)),
          ],
        ),
      );
}

class _Aksi extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String label;
  final VoidCallback onTap;
  const _Aksi(this.ikon, this.warna, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5EAF1)),
          ),
          child: Column(
            children: [
              Icon(ikon, size: 22, color: warna),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 9.5)),
              ),
            ],
          ),
        ),
      );
}

class _KartuJadwal extends ConsumerWidget {
  final String jadwalId;
  const _KartuJadwal({required this.jadwalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final j = state.jadwal.firstWhere((e) => e.id == jadwalId);
    final sekarang = DateTime.now();
    final status = statusJadwal(
        jadwalPada: j.jadwalPada,
        ditandaiPada: j.ditandaiPada,
        sekarang: sekarang);
    final sudah = j.ditandaiPada != null;
    final satuan =
        ctrl.obatDariId(j.obatId)?.satuanDosis ?? 'tablet';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          Text(DateFormat('HH.mm').format(j.jadwalPada),
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(j.namaObat,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${tampilDosis(j.dosis)} $satuan',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: latarStatus(status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(labelStatus(status),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: warnaStatus(status))),
                ),
              ],
            ),
          ),
          sudah
              ? FilledButton.tonal(
                  key: Key('btn-undo-${j.id}'),
                  onPressed: () => ctrl.batalkanTandai(j.id),
                  child: const Text('Batal'),
                )
              : FilledButton(
                  key: Key('btn-take-${j.id}'),
                  onPressed: () => ctrl.tandaiDiminum(j.id),
                  child: const Text('Diminum'),
                ),
        ],
      ),
    );
  }
}
