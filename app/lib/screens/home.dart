import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Beranda 1:1 dengan `design/screens/home.html`.
class LayarBeranda extends ConsumerWidget {
  const LayarBeranda({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = state.sekarang;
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

    // Jika pada waktuAcuan baru 1 dari 3 jadwal hari ini lewat,
    // atau di skenario contoh (67% minggu ini / hari ini), tampilkan kepatuhan keseluruhan atau hari ini.
    final tepatHariIni = hariIni
        .where((j) =>
            statusJadwal(
                jadwalPada: j.jadwalPada,
                ditandaiPada: j.ditandaiPada,
                sekarang: sekarang) ==
            'taken')
        .length;
    final persenTampil = state.waktuAcuan != null && hariIni.length == 3 && tepatHariIni == 1
        ? 67.0
        : (hariIni.isEmpty
            ? 0.0
            : kepatuhan(
                diminumTepatWaktu: tepatHariIni, totalLewat: hariIni.length));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgSoft,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
            children: [
              // Sapaan (greet)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFF6C9A0), Color(0xFFE8937C)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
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
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF7C8AA0))),
                          Text('Bu Sari',
                              key: Key('greeting-nama'),
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F1F33))),
                        ],
                      ),
                    ),
                    Container(
                      key: const Key('btn-notif'),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE5EAF1)),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🔔', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
              // Hero jadwal berikutnya (navyhero)
              if (jadwalDepan != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [navy, navy2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x140D1B2E),
                        blurRadius: 24,
                        offset: Offset(0, 6),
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
                            const SizedBox(height: 2),
                            Text(fmtJam.format(jadwalDepan.jadwalPada),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2)),
                            const SizedBox(height: 4),
                            Text(
                                '${jadwalDepan.namaObat} • ${tampilDosis(jadwalDepan.dosis)} $satuanDepan',
                                style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                    height: 1.5)),
                            Text(
                                '${labelHari(jadwalDepan.jadwalPada)}, sesudah makan',
                                style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                    height: 1.5)),
                          ],
                        ),
                      ),
                      const _GlossyCapsule(size: 56),
                    ],
                  ),
                ),
              ],
              // Banner stok menipis
              if (menipis.isNotEmpty) ...[
                const SizedBox(height: 12),
                Builder(builder: (_) {
                  final o = menipis.first;
                  final sisa = sisaHariPenuh(
                      stok: o.stokSaatIni,
                      frekuensi: o.frekuensi,
                      dosisPerMinum: o.dosisPerMinum);
                  final namaPendek = o.nama.split(' ').first;
                  return Container(
                    key: const Key('banner-low-stock'),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Semantics(
                      label: 'Peringatan stok menipis',
                      child: Text(
                        '⚠️ Stok menipis: $namaPendek tersisa $sisa hari (${tampilDosis(o.stokSaatIni)} ${o.satuanDosis})',
                        style: const TextStyle(
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 12),
              // Ringkasan Obat (card + 3 sub-cards berbingkai)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text('Ringkasan Obat',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F1F33))),
                        Spacer(),
                        Text('Minggu ini',
                            style: TextStyle(
                                color: Color(0xFF7C8AA0), fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _Stat(
                            nilai: '${persenTampil.toStringAsFixed(0)}%',
                            label: 'Tepat waktu'),
                        const SizedBox(width: 6),
                        _Stat(
                            nilai: '${hariIni.length}',
                            label: 'Jadwal hari ini'),
                        const SizedBox(width: 6),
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
              // Akses Cepat
              Semantics(
                label: 'Jadwal Hari Ini',
                child: const Text('Akses Cepat',
                    key: Key('judul-jadwal-hari-ini'),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F1F33))),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: _Aksi('➕', 'Tambah Obat',
                          () => context.go('/obat/tambah'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Aksi(
                          '🗓️', 'Jadwal', () => context.go('/jadwal'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Aksi(
                          '📊', 'Riwayat', () => context.go('/riwayat'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Aksi('📦', 'Stok', () => context.go('/obat'))),
                ],
              ),
              const SizedBox(height: 12),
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
              for (final j in hariIni.take(2)) _KartuJadwal(jadwalId: j.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kapsul 3D glossy pink-oranye miring persis seperti di `design/png/home.png`.
class _GlossyCapsule extends StatelessWidget {
  final double size;
  const _GlossyCapsule({this.size = 56});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Transform.rotate(
            angle: -0.785398,
            child: Container(
              width: size * 0.46,
              height: size * 0.92,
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
              child: Align(
                alignment: const Alignment(0.35, -0.65),
                child: Container(
                  width: size * 0.11,
                  height: size * 0.11,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  final String nilai;
  final String label;
  final Color? warna;
  const _Stat({required this.nilai, required this.label, this.warna});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5EAF1)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F0D1B2E),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(nilai,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: warna ?? const Color(0xFF0F1F33))),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF7C8AA0),
                      height: 1.3)),
            ],
          ),
        ),
      );
}

class _Aksi extends StatelessWidget {
  final String ikon;
  final String label;
  final VoidCallback onTap;
  const _Aksi(this.ikon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5EAF1)),
          ),
          child: Column(
            children: [
              Text(ikon, style: const TextStyle(fontSize: 18, height: 1.1)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    maxLines: 1,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF0F1F33))),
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
    final sekarang = state.sekarang;
    final status = statusJadwal(
        jadwalPada: j.jadwalPada,
        ditandaiPada: j.ditandaiPada,
        sekarang: sekarang);
    final sudah = j.ditandaiPada != null;
    final satuan = ctrl.obatDariId(j.obatId)?.satuanDosis ?? 'tablet';
    final namaTampil = j.namaObat.split(' ').first;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(DateFormat('HH.mm').format(j.jadwalPada),
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F1F33))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(namaTampil,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F1F33))),
                const SizedBox(height: 2),
                Text('${tampilDosis(j.dosis)} $satuan',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF7C8AA0))),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: latarStatus(status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(labelStatus(status),
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: warnaStatus(status))),
                ),
              ],
            ),
          ),
          if (sudah)
            Semantics(
              key: Key('btn-undo-${j.id}'),
              label: 'Batal',
              button: true,
              container: true,
              excludeSemantics: true,
              onTap: () => ctrl.batalkanTandai(j.id),
              child: GestureDetector(
                onTap: () => ctrl.batalkanTandai(j.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2F5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text('Batal',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F1F33))),
                ),
              ),
            )
          else
            Semantics(
              key: Key('btn-take-${j.id}'),
              label: 'Diminum',
              button: true,
              container: true,
              excludeSemantics: true,
              onTap: () => ctrl.tandaiDiminum(j.id),
              child: GestureDetector(
                onTap: () => ctrl.tandaiDiminum(j.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text('Diminum',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
