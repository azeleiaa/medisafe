import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db.dart';
import 'logic.dart';
import 'models.dart';
import 'notifications.dart';

/// Daftar obat + jadwal dari penyimpanan lokal.
class MediSafeState {
  final List<Obat> obat;
  final List<Jadwal> jadwal;
  const MediSafeState({this.obat = const [], this.jadwal = const []});
}

class MediSafeController extends Notifier<MediSafeState> {
  @override
  MediSafeState build() {
    muat();
    return const MediSafeState();
  }

  Future<void> muat() async {
    final o = await BasisData.instance.daftarObat();
    final j = await BasisData.instance.daftarJadwal();
    state = MediSafeState(obat: o, jadwal: j);
  }

  String validasi({
    required String nama,
    required double dosis,
    required int frekuensi,
    required int lamaHari,
    required double stok,
  }) {
    if (nama.trim().isEmpty) return 'Nama obat wajib diisi';
    if (dosis <= 0) return 'Dosis harus lebih dari 0';
    if (frekuensi < 1 || frekuensi > 3) return 'Frekuensi harus 1, 2, atau 3';
    if (lamaHari <= 0) return 'Lama pengobatan harus lebih dari 0 hari';
    if (stok < 0) return 'Stok tidak boleh negatif';
    return '';
  }

  /// Simpan obat baru + generate seluruh jadwal + (best-effort) notifikasi.
  Future<String> tambahObat({
    required String nama,
    required double dosis,
    String satuan = 'tablet',
    required int frekuensi,
    required int lamaHari,
    required double stok,
  }) async {
    final err = validasi(
        nama: nama, dosis: dosis, frekuensi: frekuensi, lamaHari: lamaHari, stok: stok);
    if (err.isNotEmpty) return err;
    final obat = Obat(
      nama: nama.trim(),
      dosisPerMinum: dosis,
      satuanDosis: satuan,
      frekuensi: frekuensi,
      lamaHari: lamaHari,
      stokAwal: stok,
    );
    final waktu = generateJadwal(
        frekuensi: frekuensi, lamaHari: lamaHari, mulaiHari: DateTime.now());
    final list = waktu
        .map((w) => Jadwal(
            obatId: obat.id, namaObat: obat.nama, dosis: dosis, jadwalPada: w))
        .toList();
    await BasisData.instance.simpanObat(obat);
    await BasisData.instance.simpanBanyakJadwal(list);
    for (var i = 0; i < list.length; i++) {
      await Notifikasi.instance.jadwalkan(
        id: list[i].id.hashCode & 0x7fffffff,
        judul: 'Waktunya minum obat 💊',
        isi: '${obat.nama}, ${tampilDosis(dosis)} ${obat.satuanDosis}',
        pada: list[i].jadwalPada,
      );
    }
    await muat();
    return '';
  }

  Future<void> hapusObat(String id) async {
    await BasisData.instance.hapusObat(id);
    await Notifikasi.instance.batalkanSemuaUntukObat(id);
    await muat();
  }

  /// Isi data contoh untuk mencoba aplikasi / membandingkan tampilan.
  /// Termasuk menandai 2 jadwal Amoxicillin yang sudah lewat sebagai diminum
  /// tepat waktu (20 menit setelah jadwal) agar chip & skor terlihat.
  Future<void> muatDataContoh() async {
    if (state.obat.isNotEmpty) return;
    await tambahObat(
        nama: 'Amoxicillin 500mg',
        dosis: 1,
        frekuensi: 3,
        lamaHari: 5,
        stok: 7);
    await tambahObat(
        nama: 'Paracetamol 500mg',
        dosis: 1,
        frekuensi: 2,
        lamaHari: 3,
        stok: 10);
    final amox = state.obat
        .where((o) => o.nama.startsWith('Amoxicillin'))
        .toList();
    if (amox.isEmpty) return;
    final obatAmox = amox.first;
    final sekarang = DateTime.now();
    final lewat = state.jadwal
        .where((j) =>
            j.obatId == obatAmox.id && j.jadwalPada.isBefore(sekarang))
        .toList()
      ..sort((a, b) => a.jadwalPada.compareTo(b.jadwalPada));
    var terpakai = 0.0;
    for (final j in lewat.take(2)) {
      await BasisData.instance.tandaiJadwal(
          j.id, j.jadwalPada.add(const Duration(minutes: 20)));
      terpakai += j.dosis;
    }
    if (terpakai > 0) {
      await BasisData.instance.ubahStok(
          obatAmox.id,
          (obatAmox.stokSaatIni - terpakai)
              .clamp(0, 1e9)
              .toDouble());
    }
    await muat();
  }

  Obat? obatDariId(String id) {
    for (final o in state.obat) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Tandai diminum: set waktu tandai + kurangi stok.
  Future<void> tandaiDiminum(String jadwalId) async {
    final j = state.jadwal.firstWhere((e) => e.id == jadwalId);
    if (j.ditandaiPada != null) return;
    final sekarang = DateTime.now();
    await BasisData.instance.tandaiJadwal(jadwalId, sekarang);
    final o = obatDariId(j.obatId);
    if (o != null) {
      final baru = (o.stokSaatIni - o.dosisPerMinum).clamp(0, 1e9).toDouble();
      await BasisData.instance.ubahStok(o.id, baru);
    }
    await Notifikasi.instance.batalkan(jadwalId.hashCode & 0x7fffffff);
    await muat();
  }

  /// Batalkan/reset: hapus waktu tandai + kembalikan stok.
  Future<void> batalkanTandai(String jadwalId) async {
    final j = state.jadwal.firstWhere((e) => e.id == jadwalId);
    if (j.ditandaiPada == null) return;
    await BasisData.instance.tandaiJadwal(jadwalId, null);
    final o = obatDariId(j.obatId);
    if (o != null) {
      await BasisData.instance
          .ubahStok(o.id, o.stokSaatIni + o.dosisPerMinum);
    }
    await muat();
  }

  List<Obat> obatStokMenipis() => state.obat
      .where((o) => stokMenipis(
          stok: o.stokSaatIni,
          frekuensi: o.frekuensi,
          dosisPerMinum: o.dosisPerMinum))
      .toList();

  /// Kepatuhan keseluruhan (jadwal yang waktunya sudah lewat saja).
  double kepatuhanKeseluruhan(DateTime sekarang) {
    var jatuh = 0, tepat = 0;
    for (final j in state.jadwal) {
      if (!sudahLewat(j.jadwalPada, sekarang)) continue;
      jatuh++;
      if (statusJadwal(
              jadwalPada: j.jadwalPada,
              ditandaiPada: j.ditandaiPada,
              sekarang: sekarang) ==
          'taken') tepat++;
    }
    return kepatuhan(diminumTepatWaktu: tepat, totalLewat: jatuh);
  }

  (int jatuh, int tepat) kepatuhanObat(String obatId, DateTime sekarang) {
    var jatuh = 0, tepat = 0;
    for (final j in state.jadwal.where((e) => e.obatId == obatId)) {
      if (!sudahLewat(j.jadwalPada, sekarang)) continue;
      jatuh++;
      if (statusJadwal(
              jadwalPada: j.jadwalPada,
              ditandaiPada: j.ditandaiPada,
              sekarang: sekarang) ==
          'taken') tepat++;
    }
    return (jatuh, tepat);
  }
}

String tampilDosis(double d) =>
    d == d.roundToDouble() ? d.toInt().toString() : d.toString();

final mediSafeProvider =
    NotifierProvider<MediSafeController, MediSafeState>(
        MediSafeController.new);
