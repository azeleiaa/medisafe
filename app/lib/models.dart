import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Obat yang diatur pasien/keluarga.
class Obat {
  final String id;
  final String nama;
  final double dosisPerMinum;
  final String satuanDosis;
  final int frekuensi;
  final int lamaHari;
  final double stokAwal;
  final double stokSaatIni;
  final DateTime dibuatPada;
  final bool pengingat;

  Obat({
    String? id,
    required this.nama,
    required this.dosisPerMinum,
    this.satuanDosis = 'tablet',
    required this.frekuensi,
    required this.lamaHari,
    required this.stokAwal,
    double? stokSaatIni,
    DateTime? dibuatPada,
    this.pengingat = true,
  })  : id = id ?? _uuid.v4(),
        stokSaatIni = stokSaatIni ?? stokAwal,
        dibuatPada = dibuatPada ?? DateTime.now();

  Obat copyWith({
    double? stokSaatIni,
    String? nama,
    bool? pengingat,
  }) =>
      Obat(
        id: id,
        nama: nama ?? this.nama,
        dosisPerMinum: dosisPerMinum,
        satuanDosis: satuanDosis,
        frekuensi: frekuensi,
        lamaHari: lamaHari,
        stokAwal: stokAwal,
        stokSaatIni: stokSaatIni ?? this.stokSaatIni,
        dibuatPada: dibuatPada,
        pengingat: pengingat ?? this.pengingat,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'dosisPerMinum': dosisPerMinum,
        'satuanDosis': satuanDosis,
        'frekuensi': frekuensi,
        'lamaHari': lamaHari,
        'stokAwal': stokAwal,
        'stokSaatIni': stokSaatIni,
        'dibuatPada': dibuatPada.toIso8601String(),
        'pengingat': pengingat ? 1 : 0,
      };

  factory Obat.fromMap(Map<String, Object?> m) => Obat(
        id: m['id'] as String,
        nama: m['nama'] as String,
        dosisPerMinum: (m['dosisPerMinum'] as num).toDouble(),
        satuanDosis: (m['satuanDosis'] as String?) ?? 'tablet',
        frekuensi: (m['frekuensi'] as num).toInt(),
        lamaHari: (m['lamaHari'] as num).toInt(),
        stokAwal: (m['stokAwal'] as num).toDouble(),
        stokSaatIni: (m['stokSaatIni'] as num).toDouble(),
        dibuatPada: DateTime.parse(m['dibuatPada'] as String),
        pengingat: m['pengingat'] == null
            ? true
            : (m['pengingat'] as num).toInt() == 1,
      );
}

/// Satu jadwal minum obat. Status runtime dihitung via logic.dart,
/// [ditandaiPada] null = belum ditandai.
class Jadwal {
  final String id;
  final String obatId;
  final String namaObat;
  final double dosis;
  final DateTime jadwalPada;
  final DateTime? ditandaiPada;

  Jadwal({
    String? id,
    required this.obatId,
    required this.namaObat,
    required this.dosis,
    required this.jadwalPada,
    this.ditandaiPada,
  }) : id = id ?? _uuid.v4();

  Jadwal copyWith({DateTime? Function()? ditandaiPada}) => Jadwal(
        id: id,
        obatId: obatId,
        namaObat: namaObat,
        dosis: dosis,
        jadwalPada: jadwalPada,
        ditandaiPada: ditandaiPada == null ? this.ditandaiPada : ditandaiPada(),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'obatId': obatId,
        'namaObat': namaObat,
        'dosis': dosis,
        'jadwalPada': jadwalPada.toIso8601String(),
        'ditandaiPada': ditandaiPada?.toIso8601String(),
      };

  factory Jadwal.fromMap(Map<String, Object?> m) => Jadwal(
        id: m['id'] as String,
        obatId: m['obatId'] as String,
        namaObat: m['namaObat'] as String,
        dosis: (m['dosis'] as num).toDouble(),
        jadwalPada: DateTime.parse(m['jadwalPada'] as String),
        ditandaiPada: m['ditandaiPada'] == null
            ? null
            : DateTime.parse(m['ditandaiPada'] as String),
      );
}
