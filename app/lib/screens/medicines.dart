import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../logic.dart';
import '../providers.dart';

/// Daftar obat + badge stok menipis.
class LayarObat extends ConsumerWidget {
  const LayarObat({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Obat')),
      body: state.obat.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                      'Belum ada obat.\nTekan + untuk menambahkan.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('btn-demo-obat'),
                    onPressed: () => ctrl.muatDataContoh(),
                    child: const Text('Muat Data Contoh'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
              itemCount: state.obat.length,
              itemBuilder: (c, i) {
                final o = state.obat[i];
                final sisa = sisaHariPenuh(
                    stok: o.stokSaatIni,
                    frekuensi: o.frekuensi,
                    dosisPerMinum: o.dosisPerMinum);
                final tipis = stokMenipis(
                    stok: o.stokSaatIni,
                    frekuensi: o.frekuensi,
                    dosisPerMinum: o.dosisPerMinum);
                return Card(
                  key: Key('card-obat-${o.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: ListTile(
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const Text('💊',
                            style: TextStyle(fontSize: 26)),
                      ),
                    title: Text(o.nama,
                        key: Key('nama-obat-${o.id}')),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${tampilDosis(o.dosisPerMinum)} ${o.satuanDosis} • ${o.frekuensi}x sehari • ${o.lamaHari} hari'),
                        Text('Sisa $sisa hari • stok ${tampilDosis(o.stokSaatIni)}'),
                        const SizedBox(height: 4),
                        Container(
                          key: Key('badge-stok-${o.id}'),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: tipis
                                ? const Color(0xFFFEE2E2)
                                : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            tipis ? 'Stok menipis' : 'Aman',
                            semanticsLabel: tipis
                                ? 'Stok menipis'
                                : 'Stok aman',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: tipis
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF16A34A)),
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      key: Key('btn-hapus-${o.id}'),
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Hapus obat',
                      onPressed: () async {
                        final ya = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Hapus obat?'),
                            content: Text(
                                'Hapus ${o.nama} beserta seluruh jadwalnya?'),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Batal')),
                              TextButton(
                                  key: const Key('btn-konfirmasi-hapus'),
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text('Hapus')),
                            ],
                          ),
                        );
                        if (ya == true) await ctrl.hapusObat(o.id);
                      },
                    ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('btn-tambah-obat'),
        onPressed: () => context.go('/obat/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Obat'),
      ),
    );
  }
}

/// Form tambah obat dengan validasi.
class LayarFormObat extends ConsumerStatefulWidget {
  const LayarFormObat({super.key});
  @override
  ConsumerState<LayarFormObat> createState() => _FormObatState();
}

class _FormObatState extends ConsumerState<LayarFormObat> {
  final _nama = TextEditingController();
  final _dosis = TextEditingController(text: '1');
  final _lama = TextEditingController(text: '5');
  final _stok = TextEditingController(text: '10');
  int _frek = 2;
  String? _err;

  @override
  void dispose() {
    _nama.dispose();
    _dosis.dispose();
    _lama.dispose();
    _stok.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.read(mediSafeProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Obat')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
        children: [
          TextField(
            key: const Key('field-nama'),
            controller: _nama,
            decoration: const InputDecoration(
                labelText: 'Nama obat (wajib)',
                border: OutlineInputBorder(),
                hintText: 'cth: Amoxicillin 500mg'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('field-dosis'),
                  controller: _dosis,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Dosis per minum',
                      border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const Key('field-stok'),
                  controller: _stok,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Stok awal', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Frekuensi per hari',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('1x')),
              ButtonSegment(value: 2, label: Text('2x')),
              ButtonSegment(value: 3, label: Text('3x')),
            ],
            selected: {_frek},
            onSelectionChanged: (s) => setState(() => _frek = s.first),
          ),
          Text(
            _frek == 1
                ? '1x → 08.00'
                : _frek == 2
                    ? '2x → 08.00, 20.00'
                    : '3x → 07.00, 13.00, 19.00',
            key: const Key('info-jam'),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('field-lama'),
            controller: _lama,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Lama pengobatan (hari)',
                border: OutlineInputBorder()),
          ),
          if (_err != null) ...[
            const SizedBox(height: 8),
            Text(_err!,
                key: const Key('error-form'),
                style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('btn-simpan-obat'),
            onPressed: () async {
              final msg = await ctrl.tambahObat(
                nama: _nama.text,
                dosis: double.tryParse(_dosis.text.replaceAll(',', '.')) ?? 0,
                frekuensi: _frek,
                lamaHari: int.tryParse(_lama.text) ?? 0,
                stok: double.tryParse(_stok.text.replaceAll(',', '.')) ?? -1,
              );
              if (!mounted) return;
              if (msg.isNotEmpty) {
                setState(() => _err = msg);
              } else {
                context.go('/obat');
              }
            },
            child: const Text('Simpan Obat'),
          ),
        ],
      ),
    );
  }
}
