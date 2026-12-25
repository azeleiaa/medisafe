import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../logic.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';

/// Tab Obat: "Daftar Obat" 1:1 dengan `design/Daftar Obat.png`.
class LayarObat extends ConsumerStatefulWidget {
  const LayarObat({super.key});

  @override
  ConsumerState<LayarObat> createState() => _LayarObatState();
}

class _LayarObatState extends ConsumerState<LayarObat> {
  bool _cariAktif = false;
  String _cari = '';
  final _cariCtrl = TextEditingController();

  @override
  void dispose() {
    _cariCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mediSafeProvider);
    final daftar = _cari.trim().isEmpty
        ? state.obat
        : state.obat
            .where((o) =>
                o.nama.toLowerCase().contains(_cari.trim().toLowerCase()))
            .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgSoft,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Obat',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.15,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: _cariAktif ? 'Tutup pencarian' : 'Cari obat',
                    child: GestureDetector(
                      key: const Key('btn-cari-obat'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() {
                        _cariAktif = !_cariAktif;
                        if (!_cariAktif) {
                          _cari = '';
                          _cariCtrl.clear();
                        }
                      }),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: line),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          _cariAktif ? Icons.close : Icons.search,
                          size: 20,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_cariAktif) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('field-cari-obat'),
                  controller: _cariCtrl,
                  autofocus: true,
                  onChanged: (v) => setState(() => _cari = v),
                  style: const TextStyle(fontSize: 14, color: ink),
                  decoration: InputDecoration(
                    hintText: 'Cari obat...',
                    hintStyle:
                        const TextStyle(fontSize: 14, color: inkMuted),
                    prefixIcon:
                        const Icon(Icons.search, size: 18, color: inkMuted),
                    filled: true,
                    fillColor: Colors.white,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: teal, width: 1.4),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (daftar.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: kartuPutih(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _cari.trim().isEmpty
                            ? 'Belum ada obat.'
                            : 'Obat tidak ditemukan.',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      if (_cari.trim().isEmpty) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Tekan tombol + untuk menambahkan obat dan membuat jadwal otomatis.',
                          style: TextStyle(fontSize: 12.5, color: inkSoft),
                        ),
                      ],
                    ],
                  ),
                )
              else
                for (final o in daftar) _KartuObat(obat: o),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuObat extends ConsumerWidget {
  final Obat obat;
  const _KartuObat({required this.obat});

  String _jamOtomatis(int frekuensi) => jamUntukFrekuensi(frekuensi)
      .map((e) =>
          '${e.$1.toString().padLeft(2, '0')}:${e.$2.toString().padLeft(2, '0')}')
      .join(' · ');

  Future<void> _dialogTambahStok(BuildContext context, WidgetRef ref) async {
    final hasil = await showDialog<double>(
      context: context,
      builder: (_) => _DialogTambahStok(
        nama: obat.nama,
        stokSaatIni: obat.stokSaatIni,
        satuan: obat.satuanDosis,
      ),
    );
    if (hasil != null) {
      await ref.read(mediSafeProvider.notifier).tambahStok(obat.id, hasil);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = obat;
    final sisa = sisaHariPenuh(
      stok: o.stokSaatIni,
      frekuensi: o.frekuensi,
      dosisPerMinum: o.dosisPerMinum,
    );
    final tipis = stokMenipis(
      stok: o.stokSaatIni,
      frekuensi: o.frekuensi,
      dosisPerMinum: o.dosisPerMinum,
    );

    return Container(
      key: Key('card-obat-${o.id}'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: kartuPutih(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  o.nama,
                  key: Key('nama-obat-${o.id}'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: Key('badge-stok-${o.id}'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: tipis ? warnBg : successBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tipis
                      ? 'Stok Hampir Habis ($sisa hari)'
                      : 'Stok Aman (3+ hari)',
                  semanticsLabel: tipis
                      ? 'Stok Hampir Habis ($sisa hari)'
                      : 'Stok Aman',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tipis ? warnText : successText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${tampilDosis(o.dosisPerMinum)} ${o.satuanDosis} · ${o.frekuensi}x sehari',
            style: const TextStyle(fontSize: 13, color: inkSoft),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.access_time, size: 15, color: teal),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _jamOtomatis(o.frekuensi),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: teal,
                  ),
                ),
              ),
              Text(
                'Sisa ${tampilDosis(o.stokSaatIni)} ${o.satuanDosis}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: line),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TombolKartu(
                  key: Key('btn-ubah-${o.id}'),
                  icon: Icons.edit_outlined,
                  label: 'Ubah',
                  bg: chipNeutral,
                  fg: const Color(0xFF353838),
                  onTap: () => context.go('/obat/ubah/${o.id}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TombolKartu(
                  key: Key('btn-tambah-stok-${o.id}'),
                  icon: Icons.add_box_outlined,
                  label: 'Tambah Stok',
                  bg: tealSoft,
                  fg: tealDeepText,
                  onTap: () => _dialogTambahStok(context, ref),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TombolKartu extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  const _TombolKartu({
    super.key,
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 34,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Dialog Tambah Stok; controller dimiliki state agar dibuang setelah
/// route dialog benar-benar di-unmount (bukan segera setelah pop).
class _DialogTambahStok extends StatefulWidget {
  final String nama;
  final double stokSaatIni;
  final String satuan;
  const _DialogTambahStok({
    required this.nama,
    required this.stokSaatIni,
    required this.satuan,
  });

  @override
  State<_DialogTambahStok> createState() => _DialogTambahStokState();
}

class _DialogTambahStokState extends State<_DialogTambahStok> {
  final _input = TextEditingController(text: '10');

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Tambah Stok'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.nama} · stok saat ini ${tampilDosis(widget.stokSaatIni)} ${widget.satuan}',
              style: const TextStyle(fontSize: 12.5, color: inkSoft),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('field-tambah-stok'),
              controller: _input,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 14, color: ink),
              decoration: InputDecoration(
                labelText: 'Jumlah tambahan (${widget.satuan})',
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: teal, width: 1.4),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('btn-konfirmasi-tambah-stok'),
            onPressed: () {
              final v = double.tryParse(_input.text.replaceAll(',', '.'));
              if (v != null && v > 0) Navigator.pop(context, v);
            },
            child: const Text('Tambahkan'),
          ),
        ],
      );
}

/// Form Tambah/Ubah Obat 1:1 dengan `design/Tambah Obat.png`.
class LayarFormObat extends ConsumerStatefulWidget {
  final String? obatId;
  const LayarFormObat({super.key, this.obatId});

  @override
  ConsumerState<LayarFormObat> createState() => _LayarFormObatState();
}

class _LayarFormObatState extends ConsumerState<LayarFormObat> {
  final _nama = TextEditingController();
  final _dosis = TextEditingController(text: '1');
  final _lama = TextEditingController(text: '5');
  final _stok = TextEditingController(text: '20');
  final _namaNode = FocusNode();
  final _dosisNode = FocusNode();
  final _lamaNode = FocusNode();
  final _stokNode = FocusNode();
  String _satuan = 'tablet';
  int _frek = 3;
  bool _pengingat = true;
  bool _sudahIsi = false;
  String? _err;

  bool get _modeUbah => widget.obatId != null;

  @override
  void initState() {
    super.initState();
    if (_modeUbah) {
      final o = ref.read(mediSafeProvider.notifier).obatDariId(widget.obatId!);
      if (o != null) {
        _nama.text = o.nama;
        _dosis.text = tampilDosis(o.dosisPerMinum);
        _lama.text = o.lamaHari.toString();
        _stok.text = tampilDosis(o.stokSaatIni);
        _frek = o.frekuensi;
        _pengingat = o.pengingat;
        _satuan = o.satuanDosis;
        _sudahIsi = true;
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _dosis.dispose();
    _lama.dispose();
    _stok.dispose();
    _namaNode.dispose();
    _dosisNode.dispose();
    _lamaNode.dispose();
    _stokNode.dispose();
    super.dispose();
  }

  List<String> get _opsiSatuan {
    const dasar = ['tablet', 'kapsul', 'ml', 'tetes', 'sachet'];
    if (dasar.contains(_satuan)) return dasar;
    return [...dasar, _satuan];
  }

  Widget _label(String teks, FocusNode node) => Semantics(
        label: 'Isi $teks',
        button: true,
        onTap: () => node.requestFocus(),
        child: GestureDetector(
          onTap: () => node.requestFocus(),
          behavior: HitTestBehavior.opaque,
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ),
      );

  InputDecoration _dekorInput({String? hint}) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, color: Color(0xFFA8A9A9)),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: teal, width: 1.4),
        ),
      );

  double get _dosisVal =>
      double.tryParse(_dosis.text.replaceAll(',', '.')) ?? 0;

  double get _stokVal =>
      double.tryParse(_stok.text.replaceAll(',', '.')) ?? -1;

  int get _lamaVal => int.tryParse(_lama.text) ?? 0;

  Future<void> _simpan() async {
    final ctrl = ref.read(mediSafeProvider.notifier);
    final dosis = _dosisVal;
    final stok = _stokVal;
    final lama = _lamaVal;
    final satuan = _satuan.trim().isEmpty ? 'tablet' : _satuan.trim();
    final msg = _modeUbah
        ? await ctrl.ubahObat(
            id: widget.obatId!,
            nama: _nama.text,
            dosis: dosis,
            satuan: satuan,
            frekuensi: _frek,
            lamaHari: lama,
            stok: stok,
            pengingat: _pengingat,
          )
        : await ctrl.tambahObat(
            nama: _nama.text,
            dosis: dosis,
            satuan: satuan,
            frekuensi: _frek,
            lamaHari: lama,
            stok: stok,
            pengingat: _pengingat,
          );
    if (!mounted) return;
    if (msg.isNotEmpty) {
      setState(() => _err = msg);
    } else {
      context.go('/obat');
    }
  }

  Future<void> _hapus() async {
    final o = widget.obatId == null
        ? null
        : ref.read(mediSafeProvider.notifier).obatDariId(widget.obatId!);
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus obat?'),
        content: Text(
            'Hapus ${o?.nama ?? _nama.text} beserta seluruh jadwalnya?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: const Key('btn-konfirmasi-hapus'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    await ref.read(mediSafeProvider.notifier).hapusObat(widget.obatId!);
    if (!mounted) return;
    context.go('/obat');
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.read(mediSafeProvider.notifier);
    // Pastikan form ubah terisi bila data baru selesai dimuat setelah initState.
    if (_modeUbah && !_sudahIsi) {
      final o = ctrl.obatDariId(widget.obatId!);
      if (o != null) {
        _nama.text = o.nama;
        _dosis.text = tampilDosis(o.dosisPerMinum);
        _lama.text = o.lamaHari.toString();
        _stok.text = tampilDosis(o.stokSaatIni);
        _frek = o.frekuensi;
        _pengingat = o.pengingat;
        _satuan = o.satuanDosis;
        _sudahIsi = true;
      }
    }

    final lama = _lamaVal;
    final totalJdw = _frek * (lama > 0 ? lama : 0);
    final jamStr = switch (_frek) {
      1 => '08:00',
      2 => '08:00, 20:00',
      _ => '07:00, 13:00, 19:00',
    };
    final dosisVal = _dosisVal;
    final stokVal = _stokVal;
    final warning = dosisVal > 0 &&
        stokVal >= 0 &&
        stokMenipis(
            stok: stokVal, frekuensi: _frek, dosisPerMinum: dosisVal);
    final sisaHari = warning
        ? sisaHariPenuh(
            stok: stokVal, frekuensi: _frek, dosisPerMinum: dosisVal)
        : 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: bgSoft,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    Row(
                      children: [
                        Semantics(
                          button: true,
                          label: 'Kembali',
                          child: GestureDetector(
                            key: const Key('btn-back-form'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.canPop()
                                ? context.pop()
                                : context.go('/obat'),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: line),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.arrow_back,
                                  size: 20, color: ink),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _modeUbah ? 'Ubah Obat' : 'Tambah Obat',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: ink,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: kartuPutih(radius: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Nama Obat', _namaNode),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('field-nama'),
                            controller: _nama,
                            focusNode: _namaNode,
                            style: const TextStyle(fontSize: 15, color: ink),
                            decoration: _dekorInput(hint: 'Paracetamol 500mg'),
                          ),
                          const SizedBox(height: 16),
                          _label('Dosis per Sekali Minum', _dosisNode),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const Key('field-dosis'),
                                  controller: _dosis,
                                  focusNode: _dosisNode,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  onChanged: (_) => setState(() {}),
                                  style: const TextStyle(
                                      fontSize: 15, color: ink),
                                  decoration: _dekorInput(),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Semantics(
                                  label: 'Satuan',
                                  child: Container(
                                    height: 45,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: line),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        key: const Key('field-satuan'),
                                        value: _satuan,
                                        isExpanded: true,
                                        isDense: true,
                                        icon: const Icon(
                                            Icons.keyboard_arrow_down,
                                            size: 20,
                                            color: inkSoft),
                                        style: const TextStyle(
                                            fontSize: 15,
                                            color: ink,
                                            fontFamily: 'PlusJakartaSans'),
                                        dropdownColor: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        items: _opsiSatuan
                                            .map((s) => DropdownMenuItem(
                                                  value: s,
                                                  child: Text(s),
                                                ))
                                            .toList(),
                                        onChanged: (v) {
                                          if (v != null) {
                                            setState(() => _satuan = v);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Frekuensi per Hari',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (final f in [1, 2, 3]) ...[
                                if (f > 1) const SizedBox(width: 8),
                                Expanded(
                                  child: Semantics(
                                    button: true,
                                    selected: _frek == f,
                                    child: GestureDetector(
                                      key: Key('btn-frek-$f'),
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => setState(() => _frek = f),
                                      child: Container(
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: _frek == f
                                              ? teal
                                              : chipNeutral,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: _frek == f ? teal : line,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${f}x Sehari',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: _frek == f
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: _frek == f
                                                ? Colors.white
                                                : chipNeutralText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Otomatis dijadwalkan pada $jamStr',
                            key: const Key('info-jam'),
                            style: const TextStyle(
                                fontSize: 12.5, color: inkSoft),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _label(
                                    'Lama Pengobatan (Hari)', _lamaNode),
                              ),
                              Container(
                                key: const Key('total-jadwal'),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: tealSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Total: $totalJdw jadwal',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: teal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('field-lama'),
                            controller: _lama,
                            focusNode: _lamaNode,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(fontSize: 15, color: ink),
                            decoration: _dekorInput().copyWith(
                              suffixText: 'hari',
                              suffixStyle: const TextStyle(
                                  fontSize: 13, color: inkSoft),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _label(
                            _modeUbah
                                ? 'Jumlah Stok Saat Ini'
                                : 'Jumlah Stok Awal',
                            _stokNode,
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const Key('field-stok'),
                            controller: _stok,
                            focusNode: _stokNode,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(fontSize: 15, color: ink),
                            decoration: _dekorInput().copyWith(
                              suffixText: _satuan,
                              suffixStyle: const TextStyle(
                                  fontSize: 13, color: inkSoft),
                            ),
                          ),
                          if (warning) ...[
                            const SizedBox(height: 10),
                            Container(
                              key: const Key('peringatan-stok-form'),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: warnBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline,
                                      size: 15, color: warnIcon),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Peringatan aktif: stok cukup $sisaHari hari',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: warnText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          const Divider(height: 1, thickness: 1, color: line),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pengingat Notifikasi Lokal',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Bunyi pengingat otomatis sesuai jadwal',
                                      style: TextStyle(
                                          fontSize: 12, color: inkSoft),
                                    ),
                                  ],
                                ),
                              ),
                              Semantics(
                                label: 'Pengingat Notifikasi Lokal',
                                toggled: _pengingat,
                                child: Switch(
                                  key: const Key('switch-pengingat'),
                                  value: _pengingat,
                                  onChanged: (v) =>
                                      setState(() => _pengingat = v),
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: teal,
                                  inactiveThumbColor: Colors.white,
                                  inactiveTrackColor:
                                      const Color(0xFFC4C7C6),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (_modeUbah) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        button: true,
                        child: GestureDetector(
                          key: const Key('btn-hapus-obat'),
                          behavior: HitTestBehavior.opaque,
                          onTap: _hapus,
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: dangerBg),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Hapus Obat',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: dangerText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Footer putih dengan tombol Simpan Obat
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: line)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_err != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              _err!,
                              key: const Key('error-form'),
                              style: const TextStyle(
                                color: dangerText,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Semantics(
                          button: true,
                          child: GestureDetector(
                            key: const Key('btn-simpan-obat'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _simpan,
                            child: Container(
                              height: 44,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: teal,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Simpan Obat',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
