// Aturan bisnis murni MediSafe — tanpa dependensi Flutter agar mudah di-unit-test.
// Semua waktu dalam zona lokal perangkat.
library;

/// Jam otomatis berdasarkan frekuensi (jam, menit).
List<(int, int)> jamUntukFrekuensi(int frekuensi) {
  switch (frekuensi) {
    case 1:
      return [(8, 0)];
    case 2:
      return [(8, 0), (20, 0)];
    case 3:
      return [(7, 0), (13, 0), (19, 0)];
    default:
      throw ArgumentError('Frekuensi harus 1, 2, atau 3 (dapat: $frekuensi)');
  }
}

/// Total jadwal = frekuensi x lama hari.
int totalJadwal(int frekuensi, int lamaHari) => frekuensi * lamaHari;

/// Generate daftar waktu jadwal mulai [mulaiHari] (bagian tanggal saja dipakai).
/// Contoh: 3x sehari x 5 hari = 15 jadwal.
List<DateTime> generateJadwal({
  required int frekuensi,
  required int lamaHari,
  required DateTime mulaiHari,
}) {
  if (lamaHari <= 0) throw ArgumentError('Lama hari harus > 0');
  final jam = jamUntukFrekuensi(frekuensi);
  final dasar = DateTime(mulaiHari.year, mulaiHari.month, mulaiHari.day);
  final hasil = <DateTime>[];
  for (var h = 0; h < lamaHari; h++) {
    for (final (jj, mm) in jam) {
      hasil.add(dasar.add(Duration(days: h, hours: jj, minutes: mm)));
    }
  }
  hasil.sort();
  return hasil;
}

/// Batas keterlambatan: 120 menit.
const batasTerlambatMenit = 120;

/// Status tampilan jadwal.
/// - 'pending' : belum ditandai & masih dalam jendela 120 mnt
/// - 'taken'   : ditandai dalam <= 120 mnt (Tepat Waktu / Sudah Diminum)
/// - 'late'    : ditandai > 120 mnt (tercatat diminum tapi Terlewat)
/// - 'missed'  : lewat 120 mnt tanpa ditandai (Terlewat)
String statusJadwal({
  required DateTime jadwalPada,
  DateTime? ditandaiPada,
  required DateTime sekarang,
}) {
  if (ditandaiPada != null) {
    final selisih = ditandaiPada.difference(jadwalPada).inMinutes;
    return selisih <= batasTerlambatMenit ? 'taken' : 'late';
  }
  final lewat = sekarang.difference(jadwalPada).inMinutes;
  return lewat > batasTerlambatMenit ? 'missed' : 'pending';
}

/// Jadwal dianggap "sudah lewat waktunya" (masuk penyebut kepatuhan).
bool sudahLewat(DateTime jadwalPada, DateTime sekarang) =>
    !jadwalPada.isAfter(sekarang);

/// Sisa hari penuh = floor(stok / (frekuensi * dosisPerMinum)).
int sisaHariPenuh({
  required double stok,
  required int frekuensi,
  required double dosisPerMinum,
}) {
  if (dosisPerMinum <= 0 || frekuensi <= 0) return 0;
  return (stok / (frekuensi * dosisPerMinum)).floor();
}

/// Peringatan stok muncul jika sisa hari penuh <= 2.
bool stokMenipis({
  required double stok,
  required int frekuensi,
  required double dosisPerMinum,
}) =>
    sisaHariPenuh(stok: stok, frekuensi: frekuensi, dosisPerMinum: dosisPerMinum) <=
    2;

/// Kepatuhan (%) = diminum tepat waktu / jadwal yang waktunya sudah lewat x 100.
/// Jadwal masa depan tidak dihitung. 0 jadwal lewat -> 0.0 (netral, tampil '-').
double kepatuhan({
  required int diminumTepatWaktu,
  required int totalLewat,
}) {
  if (totalLewat <= 0) return 0.0;
  return diminumTepatWaktu / totalLewat * 100.0;
}
