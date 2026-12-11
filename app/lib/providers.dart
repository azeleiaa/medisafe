import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db.dart';
import 'logic.dart';
import 'models.dart';
import 'notifications.dart';

/// Daftar obat + jadwal dari penyimpanan lokal.
class MediSafeState {
  final List<Obat> obat;
  final List<Jadwal> jadwal;
  final DateTime? waktuAcuan;
  const MediSafeState({
    this.obat = const [],
    this.jadwal = const [],
    this.waktuAcuan,
  });

  DateTime get sekarang => waktuAcuan ?? DateTime.now();
}

class MediSafeController extends Notifier<MediSafeState> {
  @override
  MediSafeState build() {
    muat();
    return const MediSafeState();
  }

  Future<void> muat({DateTime? acuan}) async {
    final o = await BasisData.instance.daftarObat();
    final j = await BasisData.instance.daftarJadwal();
    state = MediSafeState(
      obat: o,
      jadwal: j,
      waktuAcuan: acuan ?? state.waktuAcuan,
    );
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
        nama: nama,
        dosis: dosis,
        frekuensi: frekuensi,
        lamaHari: lamaHari,
        stok: stok);
    if (err.isNotEmpty) return err;
    final mulai = state.sekarang;
    final obat = Obat(
      nama: nama.trim(),
      dosisPerMinum: dosis,
      satuanDosis: satuan,
      frekuensi: frekuensi,
      lamaHari: lamaHari,
      stokAwal: stok,
      dibuatPada: DateTime.now(),
    );
    final waktu = generateJadwal(
        frekuensi: frekuensi, lamaHari: lamaHari, mulaiHari: mulai);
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

  /// Isi data contoh sesuai skenario plan design:
  /// - Amoxicillin 500mg: 1 tablet, 3x sehari, 5 hari, sisa stok 7 tablet (2 hari -> Stok menipis)
  ///   15 jadwal (12 diminum tepat waktu, 3 terlewat -> kepatuhan 80%;
  ///   hari ini 07.00 Tepat Waktu, 13.00 & 19.00 Belum Diminum).
  /// - Paracetamol 500mg: 1 tablet, 2x sehari, 3 hari, stok 10 tablet (5 hari -> Aman).
  Future<void> muatDataContoh() async {
    if (state.obat.isNotEmpty) return;
    final kini = DateTime.now();
    final acuan = DateTime(kini.year, kini.month, kini.day, 9, 41);
    final hariIni0 = DateTime(kini.year, kini.month, kini.day);

    final amox = Obat(
      nama: 'Amoxicillin 500mg',
      dosisPerMinum: 1,
      satuanDosis: 'tablet',
      frekuensi: 3,
      lamaHari: 5,
      stokAwal: 19,
      stokSaatIni: 7,
      dibuatPada: acuan.subtract(const Duration(minutes: 2)),
    );
    final para = Obat(
      nama: 'Paracetamol 500mg',
      dosisPerMinum: 1,
      satuanDosis: 'tablet',
      frekuensi: 2,
      lamaHari: 3,
      stokAwal: 10,
      stokSaatIni: 10,
      dibuatPada: acuan.subtract(const Duration(minutes: 1)),
    );

    // 15 jadwal Amoxicillin: 4 hari lalu s/d hari ini (3x sehari: 07.00, 13.00, 19.00)
    // cộng 2 jadwal masa depan agar 15 jadwal sudah lewat (12 taken + 3 missed = 80%)
    // dan hari ini punya 07.00 (taken), 13.00 (pending), 19.00 (pending).
    final waktuAmox = <Jadwal>[];
    final jam3 = [(7, 0), (13, 0), (19, 0)];
    var idxLewat = 0;
    for (var d = -4; d <= 0; d++) {
      final tgl = hariIni0.add(Duration(days: d));
      for (final (jj, mm) in jam3) {
        final w = tgl.add(Duration(hours: jj, minutes: mm));
        if (d < 0) {
          // 12 jadwal di 4 hari sebelumnya: 11 taken, 1 missed
          // ditambah 2 jadwal ekstra kemarin malam yang missed -> total lewat: 12 taken, 3 missed (15 lewat = 80%)
          final taken = idxLewat < 11;
          idxLewat++;
          waktuAmox.add(Jadwal(
            obatId: amox.id,
            namaObat: amox.nama,
            dosis: 1,
            jadwalPada: w,
            ditandaiPada: taken ? w.add(const Duration(minutes: 20)) : null,
          ));
        } else {
          // Hari ini: 07.00 sudah diminum (07.20), 13.00 & 19.00 belum diminum
          final isPagi = jj == 7;
          waktuAmox.add(Jadwal(
            obatId: amox.id,
            namaObat: amox.nama,
            dosis: 1,
            jadwalPada: w,
            ditandaiPada: isPagi ? w.add(const Duration(minutes: 20)) : null,
          ));
        }
      }
    }
    // Tambah 2 jadwal lampau terlewat supaya penyebut yang sudah lewat = 15 (12 diminum / 15 = 80%)
    for (var extra = 5; extra <= 6; extra++) {
      final w = hariIni0
          .subtract(Duration(days: extra))
          .add(const Duration(hours: 13));
      waktuAmox.add(Jadwal(
        obatId: amox.id,
        namaObat: amox.nama,
        dosis: 1,
        jadwalPada: w,
        ditandaiPada: null,
      ));
    }

    await BasisData.instance.simpanObat(amox);
    await BasisData.instance.simpanObat(para);
    await BasisData.instance.simpanBanyakJadwal(waktuAmox);
    await muat(acuan: acuan);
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
    // Jika jadwal masih di masa depan terhadap waktuAcuan, tandai tepat pada jam jadwal
    // agar statusnya 'taken' (Tepat Waktu).
    final acuan = state.sekarang;
    final waktuTandai =
        acuan.isBefore(j.jadwalPada) ? j.jadwalPada : acuan;
    await BasisData.instance.tandaiJadwal(jadwalId, waktuTandai);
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
          'taken') {
        tepat++;
      }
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
          'taken') {
        tepat++;
      }
    }
    return (jatuh, tepat);
  }
}

String tampilDosis(double d) =>
    d == d.roundToDouble() ? d.toInt().toString() : d.toString();

final mediSafeProvider =
    NotifierProvider<MediSafeController, MediSafeState>(
        MediSafeController.new);
