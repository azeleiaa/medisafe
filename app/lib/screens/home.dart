import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Beranda: jadwal berikutnya, banner stok, ringkasan, akses cepat, jadwal hari ini.
class LayarBeranda extends ConsumerWidget {
  const LayarBeranda({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final sekarang = DateTime.now();
    final fmtJam = DateFormat('HH.mm');
    final fmtHari = DateFormat('EEEE, d MMM yyyy', 'id');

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
    final menipis = ctrl.obatStokMenipis();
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

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat datang 👋',
                style: TextStyle(fontSize: 12, color: Colors.white70)),
            Text('Bu Sari',
                key: Key('greeting-nama'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            key: Key('btn-notif'),
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifikasi',
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (menipis.isNotEmpty)
            Container(
              key: const Key('banner-low-stock'),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Semantics(
                label: 'Peringatan stok menipis',
                child: Text(
                  '⚠️ Stok menipis: ${menipis.map((o) => '${o.nama} (sisa ${sisaHariPenuh(stok: o.stokSaatIni, frekuensi: o.frekuensi, dosisPerMinum: o.dosisPerMinum)} hari)').join(', ')}. Segera beli lagi!',
                  style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
              ),
            ),
          if (berikutnya.isNotEmpty)
            Card(
              color: navy,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Jadwal Berikutnya',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          Text(fmtJam.format(berikutnya.first.jadwalPada),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                          Text(
                            '${berikutnya.first.namaObat} • ${tampilDosis(berikutnya.first.dosis)}',
                            style: const TextStyle(
                                color: Color(0xFFCBD5E1), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Text('💊', style: TextStyle(fontSize: 48)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(fmtHari.format(sekarang),
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan Obat',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                          child: _Stat(
                              nilai: '${persenHariIni.toStringAsFixed(0)}%',
                              label: 'Tepat waktu')),
                      Expanded(
                          child:
                              _Stat(nilai: '${hariIni.length}', label: 'Jadwal hari ini')),
                      Expanded(
                          child: _Stat(
                              nilai: menipis.isEmpty
                                  ? 'Aman'
                                  : '${menipis.length} obat',
                              label: 'Sisa stok min.')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Akses Cepat',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              _Aksi('➕', 'Tambah', () => context.go('/obat/tambah')),
              _Aksi('🗓️', 'Jadwal', () => context.go('/jadwal')),
              _Aksi('📊', 'Riwayat', () => context.go('/riwayat')),
              _Aksi('📦', 'Stok', () => context.go('/obat')),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Jadwal Hari Ini',
              key: Key('judul-jadwal-hari-ini'),
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (hariIni.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                    'Belum ada jadwal hari ini. Tambahkan obat dulu yuk!'),
              ),
            ),
          for (final j in hariIni) _KartuJadwal(jadwalId: j.id),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String nilai;
  final String label;
  const _Stat({required this.nilai, required this.label});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(nilai,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(label,
              style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      );
}

class _Aksi extends StatelessWidget {
  final String ikon;
  final String label;
  final VoidCallback onTap;
  const _Aksi(this.ikon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Text(ikon, style: const TextStyle(fontSize: 20)),
                  Text(label, style: const TextStyle(fontSize: 10)),
                ],
              ),
            ),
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
    return Card(
      child: ListTile(
        leading: Text(DateFormat('HH.mm').format(j.jadwalPada),
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold)),
        title: Text(j.namaObat),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${tampilDosis(j.dosis)} diminum'),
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
                      fontWeight: FontWeight.bold,
                      color: warnaStatus(status))),
            ),
          ],
        ),
        trailing: sudah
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
      ),
    );
  }
}
