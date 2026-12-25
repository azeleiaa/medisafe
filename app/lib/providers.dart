import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db.dart';
import 'logic.dart';
import 'models.dart';
import 'notifications.dart';

/// Daftar obat + jadwal dari penyimpanan lokal.
class MediSafeState {
  final List<Obat> obat;
  final List<Jadwal> jadwal;
  const MediSafeState({
    this.obat = const [],
    this.jadwal = const [],
  });
}

class MediSafeController extends Notifier<MediSafeState> {
  @override
  MediSafeState build() {
    muat().then((_) async {
      try {
        await sinkronkanNotifikasi();
      } catch (_) {}
    });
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

  int _idNotif(Jadwal j) => j.id.hashCode & 0x7fffffff;

  Future<void> _jadwalkanNotif(Jadwal j, Obat o) => Notifikasi.instance.jadwalkan(
        id: _idNotif(j),
        judul: 'Waktunya minum obat 💊',
        isi: '${o.nama}, ${tampilDosis(o.dosisPerMinum)} ${o.satuanDosis}',
        pada: j.jadwalPada,
      );

  /// Sinkronkan ulang semua pengingat dengan jadwal di database.
  /// Dipanggil saat aplikasi dibuka: membatalkan alarm lama (mis. sisa versi
  /// inexact / jadwal yang sudah lewat) lalu menjadwalkan ulang jadwal
  /// mendatang yang belum diminum dan pengingatnya aktif.
  Future<void> sinkronkanNotifikasi() async {
    await Notifikasi.instance.batalkanSemua();
    final sekarang = DateTime.now();
    for (final j in state.jadwal) {
      if (j.ditandaiPada != null || !j.jadwalPada.isAfter(sekarang)) continue;
      final o = obatDariId(j.obatId);
      if (o == null || !o.pengingat) continue;
      await _jadwalkanNotif(j, o);
    }
  }

  /// Simpan obat baru + generate seluruh jadwal + (best-effort) notifikasi.
  /// Aturan: total jadwal = frekuensi x lama hari; jam 1x=[08.00],
  /// 2x=[08.00, 20.00], 3x=[07.00, 13.00, 19.00].
  Future<String> tambahObat({
    required String nama,
    required double dosis,
    String satuan = 'tablet',
    required int frekuensi,
    required int lamaHari,
    required double stok,
    bool pengingat = true,
  }) async {
    final err = validasi(
        nama: nama,
        dosis: dosis,
        frekuensi: frekuensi,
        lamaHari: lamaHari,
        stok: stok);
    if (err.isNotEmpty) return err;
    final obat = Obat(
      nama: nama.trim(),
      dosisPerMinum: dosis,
      satuanDosis: satuan,
      frekuensi: frekuensi,
      lamaHari: lamaHari,
      stokAwal: stok,
      dibuatPada: DateTime.now(),
      pengingat: pengingat,
    );
    final waktu = generateJadwal(
        frekuensi: frekuensi,
        lamaHari: lamaHari,
        mulaiHari: DateTime.now());
    final list = waktu
        .map((w) => Jadwal(
            obatId: obat.id, namaObat: obat.nama, dosis: dosis, jadwalPada: w))
        .toList();
    await BasisData.instance.simpanObat(obat);
    await BasisData.instance.simpanBanyakJadwal(list);
    if (pengingat) {
      for (final j in list) {
        await _jadwalkanNotif(j, obat);
      }
    }
    await muat();
    return '';
  }

  /// Ubah data obat. Jadwal yang sudah lewat/tertandai dipertahankan sebagai
  /// riwayat; jadwal mendatang yang belum ditandai dibuat ulang sesuai
  /// frekuensi & lama pengobatan baru (dihitung dari tanggal mulai obat).
  Future<String> ubahObat({
    required String id,
    required String nama,
    required double dosis,
    String satuan = 'tablet',
    required int frekuensi,
    required int lamaHari,
    required double stok,
    bool pengingat = true,
  }) async {
    final err = validasi(
        nama: nama,
        dosis: dosis,
        frekuensi: frekuensi,
        lamaHari: lamaHari,
        stok: stok);
    if (err.isNotEmpty) return err;
    final lama = obatDariId(id);
    if (lama == null) return 'Obat tidak ditemukan';
    final sekarang = DateTime.now();
    final baru = Obat(
      id: id,
      nama: nama.trim(),
      dosisPerMinum: dosis,
      satuanDosis: satuan,
      frekuensi: frekuensi,
      lamaHari: lamaHari,
      stokAwal: lama.stokAwal,
      stokSaatIni: stok,
      dibuatPada: lama.dibuatPada,
      pengingat: pengingat,
    );
    await BasisData.instance.simpanObat(baru);

    final jadwalObat = state.jadwal.where((j) => j.obatId == id).toList();
    // Batalkan notifikasi jadwal mendatang yang lama.
    for (final j in jadwalObat) {
      if (j.jadwalPada.isAfter(sekarang)) {
        await Notifikasi.instance.batalkan(_idNotif(j));
      }
    }
    // Hapus jadwal mendatang yang belum ditandai.
    final dihapus = jadwalObat
        .where((j) => j.ditandaiPada == null && j.jadwalPada.isAfter(sekarang))
        .toList();
    final idDihapus = dihapus.map((j) => j.id).toSet();
    await BasisData.instance.hapusBanyakJadwal(idDihapus.toList());
    // Samakan nama & dosis pada jadwal yang tersisa (riwayat/tertandai).
    await BasisData.instance
        .ubahJadwalUntukObat(id, nama: baru.nama, dosis: dosis);

    final waktu = generateJadwal(
      frekuensi: frekuensi,
      lamaHari: lamaHari,
      mulaiHari: lama.dibuatPada,
    );
    final waktuAda = jadwalObat
        .where((j) => !idDihapus.contains(j.id))
        .map((j) => j.jadwalPada)
        .toSet();
    final buat = <Jadwal>[];
    for (final w in waktu) {
      if (!w.isAfter(sekarang)) continue;
      if (waktuAda.contains(w)) continue;
      buat.add(Jadwal(
          obatId: id, namaObat: baru.nama, dosis: dosis, jadwalPada: w));
    }
    await BasisData.instance.simpanBanyakJadwal(buat);
    if (pengingat) {
      for (final j in buat) {
        await _jadwalkanNotif(j, baru);
      }
    }
    await muat();
    return '';
  }

  /// Tambah stok obat (dari tombol "Tambah Stok" di kartu obat).
  Future<void> tambahStok(String id, double jumlah) async {
    final o = obatDariId(id);
    if (o == null || jumlah <= 0) return;
    final baru = (o.stokSaatIni + jumlah).clamp(0, 1e9).toDouble();
    await BasisData.instance.ubahStok(id, baru);
    await muat();
  }

  Future<void> hapusObat(String id) async {
    for (final j in state.jadwal.where((j) => j.obatId == id)) {
      await Notifikasi.instance.batalkan(_idNotif(j));
    }
    await BasisData.instance.hapusObat(id);
    await muat();
  }

  Obat? obatDariId(String id) {
    for (final o in state.obat) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Tandai diminum: set waktu tandai + kurangi stok sesuai dosis.
  Future<void> tandaiDiminum(String jadwalId) async {
    final j = state.jadwal.firstWhere((e) => e.id == jadwalId);
    if (j.ditandaiPada != null) return;
    final sekarang = DateTime.now();
    // Jadwal masa depan ditandai tepat pada jamnya -> status 'taken'.
    final waktuTandai =
        sekarang.isBefore(j.jadwalPada) ? j.jadwalPada : sekarang;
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
      // Pengingat yang tadi dibatalkan saat ditandai dipasang lagi bila
      // jadwalnya masih di masa depan.
      if (o.pengingat) await _jadwalkanNotif(j, o);
    }
    await muat();
  }

  /// Obat yang stoknya cukup <= 2 hari penuh.
  List<Obat> obatStokMenipis() => state.obat
      .where((o) => stokMenipis(
          stok: o.stokSaatIni,
          frekuensi: o.frekuensi,
          dosisPerMinum: o.dosisPerMinum))
      .toList();

  /// Kepatuhan = diminum tepat waktu / jadwal yang sudah lewat x 100%.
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
