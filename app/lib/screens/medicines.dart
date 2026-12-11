import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../logic.dart';
import '../providers.dart';
import '../theme.dart';

/// Daftar Obat 1:1 dengan `design/screens/obat.html`.
class LayarObat extends ConsumerStatefulWidget {
  const LayarObat({super.key});

  @override
  ConsumerState<LayarObat> createState() => _LayarObatState();
}

class _LayarObatState extends ConsumerState<LayarObat> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mediSafeProvider);
    final ctrl = ref.read(mediSafeProvider.notifier);
    final menipis = ctrl.obatStokMenipis();
    final daftar = state.obat
        .where((o) =>
            _cari.isEmpty ||
            o.nama.toLowerCase().contains(_cari.toLowerCase()))
        .toList();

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
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.go('/home'),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            alignment: Alignment.center,
                            child: const Text('‹',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: navy)),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text('Daftar Obat',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white)),
                              const SizedBox(height: 4),
                              Text(
                                '${state.obat.length} obat aktif • ${menipis.length} perlu perhatian',
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF9FB3C8)),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => ctrl.muatDataContoh(),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            alignment: Alignment.center,
                            child: const Text('⋮',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: navy)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                hintText: 'Cari obat...',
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
                              style: TextStyle(fontSize: 16, color: navy)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Body putih melengkung di atas (border-radius: 28px 28px 0 0)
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
                      if (state.obat.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFEEF2F7)),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Belum ada obat.\nTekan + Tambah Obat atau muat contoh.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                key: const Key('btn-demo-obat'),
                                onPressed: () => ctrl.muatDataContoh(),
                                child: const Text('Muat Data Contoh'),
                              ),
                            ],
                          ),
                        ),
                      for (var i = 0; i < daftar.length; i++)
                        Builder(builder: (_) {
                          final o = daftar[i];
                          final sisa = sisaHariPenuh(
                              stok: o.stokSaatIni,
                              frekuensi: o.frekuensi,
                              dosisPerMinum: o.dosisPerMinum);
                          final tipis = stokMenipis(
                              stok: o.stokSaatIni,
                              frekuensi: o.frekuensi,
                              dosisPerMinum: o.dosisPerMinum);
                          final isSuntik =
                              o.nama.toLowerCase().contains('paracetamol') ||
                                  i % 2 == 1;
                          return Container(
                            key: Key('card-obat-${o.id}'),
                            margin: const EdgeInsets.only(bottom: 12),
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
                            child: Row(
                              children: [
                                if (isSuntik)
                                  const Text('💉',
                                      style: TextStyle(fontSize: 34))
                                else
                                  const _MiniCapsule(),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(o.nama,
                                          key: Key('nama-obat-${o.id}'),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0F1F33))),
                                      const SizedBox(height: 5),
                                      Text(
                                        '${tampilDosis(o.dosisPerMinum)} ${o.satuanDosis} • ${o.frekuensi}x sehari • ${o.lamaHari} hari',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF7C8AA0),
                                            height: 1.5),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Sisa $sisa hari • stok ${tampilDosis(o.stokSaatIni)} ${o.satuanDosis}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF7C8AA0),
                                            height: 1.5),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        key: Key('badge-stok-${o.id}'),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: tipis
                                              ? const Color(0xFFFEE2E2)
                                              : const Color(0xFFDCFCE7),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          tipis ? 'Stok menipis' : 'Aman',
                                          semanticsLabel: tipis
                                              ? 'Stok menipis'
                                              : 'Stok aman',
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: tipis
                                                  ? const Color(0xFFDC2626)
                                                  : const Color(0xFF16A34A)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  key: Key('btn-hapus-${o.id}'),
                                  onTap: () async {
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
                                              key: const Key(
                                                  'btn-konfirmasi-hapus'),
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text('Hapus')),
                                        ],
                                      ),
                                    );
                                    if (ya == true) await ctrl.hapusObat(o.id);
                                  },
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: navy,
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text('→',
                                        style: TextStyle(
                                            fontSize: 16, color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      // Kartu Tanya Apoteker? (background var(--soft))
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1F8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFEEF2F7)),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Tanya Apoteker?',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF0F1F33))),
                                  SizedBox(height: 5),
                                  Text('Konsultasi aturan minum obat',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF7C8AA0))),
                                ],
                              ),
                            ),
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: navy,
                              ),
                              alignment: Alignment.center,
                              child: const Text('→',
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                      // Tombol + Tambah Obat full-width pill
                      GestureDetector(
                        key: const Key('btn-tambah-obat'),
                        onTap: () => context.go('/obat/tambah'),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 13, horizontal: 18),
                          decoration: BoxDecoration(
                            color: navy,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: const Text('+ Tambah Obat',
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
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniCapsule extends StatelessWidget {
  const _MiniCapsule();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: Transform.rotate(
            angle: -0.785398,
            child: Container(
              width: 17,
              height: 34,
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
              ),
            ),
          ),
        ),
      );
}

/// Form Tambah Obat 1:1 dengan `design/screens/obat-form.html`.
class LayarFormObat extends ConsumerStatefulWidget {
  const LayarFormObat({super.key});
  @override
  ConsumerState<LayarFormObat> createState() => _FormObatState();
}

class _FormObatState extends ConsumerState<LayarFormObat> {
  final _nama = TextEditingController();
  final _dosis = TextEditingController(text: '1');
  final _satuan = TextEditingController(text: 'tablet');
  final _lama = TextEditingController(text: '5');
  final _stok = TextEditingController(text: '20');
  final _namaNode = FocusNode();
  final _dosisNode = FocusNode();
  final _satuanNode = FocusNode();
  final _lamaNode = FocusNode();
  final _stokNode = FocusNode();
  int _frek = 3;
  String? _err;

  @override
  void dispose() {
    _nama.dispose();
    _dosis.dispose();
    _satuan.dispose();
    _lama.dispose();
    _stok.dispose();
    _namaNode.dispose();
    _dosisNode.dispose();
    _satuanNode.dispose();
    _lamaNode.dispose();
    _stokNode.dispose();
    super.dispose();
  }

  /// Label yang bisa diketuk (Maestro + pembaca layar) untuk fokus ke field.
  Widget _labelKetuk(String label, FocusNode node) => Semantics(
        label: 'Isi $label',
        button: true,
        onTap: () => node.requestFocus(),
        child: GestureDetector(
          onTap: () => node.requestFocus(),
          behavior: HitTestBehavior.opaque,
          child: Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF7C8AA0))),
        ),
      );

  InputDecoration _dekorInput(String labelSemantik, {String? hint}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF0F1F33)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: navy, width: 1.4),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.read(mediSafeProvider.notifier);
    final lamaInt = int.tryParse(_lama.text) ?? 5;
    final totalJdw = _frek * (lamaInt > 0 ? lamaInt : 5);
    final jamStr = _frek == 1
        ? '1x → 08.00'
        : _frek == 2
            ? '2x → 08.00, 20.00'
            : '3x → 07.00, 13.00, 19.00';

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
              // Header (greet)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/obat'),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFE5EAF1)),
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
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tambah Obat',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F1F33))),
                        Text('Jadwal otomatis dibuat',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFF7C8AA0))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Card 1: Nama obat (wajib)
              _FormCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    _labelKetuk('Nama obat (wajib)', _namaNode),
                    const SizedBox(height: 6),
                    TextField(
                      key: const Key('field-nama'),
                      controller: _nama,
                      focusNode: _namaNode,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF0F1F33)),
                      decoration: _dekorInput('Nama obat (wajib)',
                          hint: 'Amoxicillin 500mg'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Card 2: Dosis per minum + Satuan
              _FormCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _labelKetuk('Dosis per minum', _dosisNode),
                          const SizedBox(height: 6),
                          TextField(
                            key: const Key('field-dosis'),
                            controller: _dosis,
                            focusNode: _dosisNode,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF0F1F33)),
                            decoration: _dekorInput('Dosis per minum'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _labelKetuk('Satuan', _satuanNode),
                          const SizedBox(height: 6),
                          TextField(
                            key: const Key('field-satuan'),
                            controller: _satuan,
                            focusNode: _satuanNode,
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF0F1F33)),
                            decoration: _dekorInput('Satuan'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Card 3: Frekuensi per hari (3 pil)
              _FormCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Frekuensi per hari',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7C8AA0))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final f in [1, 2, 3]) ...[
                          if (f > 1) const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _frek = f),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _frek == f ? navy : Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                      color: _frek == f
                                          ? navy
                                          : const Color(0xFFE5EAF1)),
                                ),
                                alignment: Alignment.center,
                                child: Text('${f}x',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: _frek == f
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: _frek == f
                                            ? Colors.white
                                            : const Color(0xFF0F1F33))),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$jamStr • total $totalJdw jadwal',
                      key: const Key('info-jam'),
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF7C8AA0)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Card 4: Lama (hari) + Stok awal
              _FormCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _labelKetuk('Lama (hari)', _lamaNode),
                          const SizedBox(height: 6),
                          TextField(
                            key: const Key('field-lama'),
                            controller: _lama,
                            focusNode: _lamaNode,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF0F1F33)),
                            decoration: _dekorInput('Lama pengobatan (hari)'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _labelKetuk('Stok awal', _stokNode),
                          const SizedBox(height: 6),
                          TextField(
                            key: const Key('field-stok'),
                            controller: _stok,
                            focusNode: _stokNode,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF0F1F33)),
                            decoration: _dekorInput('Stok awal'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_err != null) ...[
                const SizedBox(height: 8),
                Text(_err!,
                    key: const Key('error-form'),
                    style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 12),
              // Tombol Simpan Obat ->
              GestureDetector(
                key: const Key('btn-simpan-obat'),
                onTap: () async {
                  final msg = await ctrl.tambahObat(
                    nama: _nama.text,
                    dosis:
                        double.tryParse(_dosis.text.replaceAll(',', '.')) ?? 0,
                    satuan:
                        _satuan.text.trim().isEmpty ? 'tablet' : _satuan.text.trim(),
                    frekuensi: _frek,
                    lamaHari: int.tryParse(_lama.text) ?? 0,
                    stok:
                        double.tryParse(_stok.text.replaceAll(',', '.')) ?? -1,
                  );
                  if (!context.mounted) return;
                  if (msg.isNotEmpty) {
                    setState(() => _err = msg);
                  } else {
                    context.go('/obat');
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Simpan Obat →',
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

class _FormCard extends StatelessWidget {
  final Widget child;
  const _FormCard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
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
        child: child,
      );
}
