import 'package:flutter_test/flutter_test.dart';
import 'package:medisafe/logic.dart';

void main() {
  group('Aturan bisnis MediSafe', () {
    test('Generate 15 jadwal: 3x sehari selama 5 hari', () {
      final mulai = DateTime(2026, 12, 11);
      final hasil =
          generateJadwal(frekuensi: 3, lamaHari: 5, mulaiHari: mulai);
      // Contoh uji: 3 x 5 = 15 jadwal
      expect(hasil.length, 15);
      expect(totalJadwal(3, 5), 15);
      // Jam otomatis 07.00, 13.00, 19.00
      expect(hasil.first, DateTime(2026, 12, 11, 7, 0));
      expect(hasil[1], DateTime(2026, 12, 11, 13, 0));
      expect(hasil[2], DateTime(2026, 12, 11, 19, 0));
      expect(hasil.last, DateTime(2026, 12, 15, 19, 0));
    });

    test('Jam otomatis per frekuensi', () {
      expect(jamUntukFrekuensi(1), [(8, 0)]);
      expect(jamUntukFrekuensi(2), [(8, 0), (20, 0)]);
      expect(jamUntukFrekuensi(3), [(7, 0), (13, 0), (19, 0)]);
      expect(totalJadwal(1, 7), 7);
      expect(totalJadwal(2, 3), 6);
    });

    test('Terlambat vs tepat: 14.30 tepat, 15.30 terlewat (jadwal 13.00)', () {
      final jadwal = DateTime(2026, 12, 11, 13, 0);
      // Ditandai 14.30 (90 mnt) -> Tepat Waktu
      expect(
        statusJadwal(
          jadwalPada: jadwal,
          ditandaiPada: DateTime(2026, 12, 11, 14, 30),
          sekarang: DateTime(2026, 12, 11, 16),
        ),
        'taken',
      );
      // Ditandai 15.30 (150 mnt) -> Terlewat
      expect(
        statusJadwal(
          jadwalPada: jadwal,
          ditandaiPada: DateTime(2026, 12, 11, 15, 30),
          sekarang: DateTime(2026, 12, 11, 16),
        ),
        'late',
      );
      // Lewat 15.00 tanpa ditandai -> Terlewat
      expect(
        statusJadwal(
          jadwalPada: jadwal,
          ditandaiPada: null,
          sekarang: DateTime(2026, 12, 11, 15, 1),
        ),
        'missed',
      );
      // Belum lewat & belum ditandai -> Belum Diminum
      expect(
        statusJadwal(
          jadwalPada: jadwal,
          ditandaiPada: null,
          sekarang: DateTime(2026, 12, 11, 12, 0),
        ),
        'pending',
      );
    });

    test('Peringatan stok: 7 tablet muncul, 9 tablet tidak (3x1/hari)', () {
      // floor(7/3)=2 -> MUNCUL ; floor(9/3)=3 -> TIDAK
      expect(sisaHariPenuh(stok: 7, frekuensi: 3, dosisPerMinum: 1), 2);
      expect(
          stokMenipis(stok: 7, frekuensi: 3, dosisPerMinum: 1), isTrue);
      expect(sisaHariPenuh(stok: 9, frekuensi: 3, dosisPerMinum: 1), 3);
      expect(
          stokMenipis(stok: 9, frekuensi: 3, dosisPerMinum: 1), isFalse);
    });

    test('Kepatuhan 12 dari 15 = 80%', () {
      expect(kepatuhan(diminumTepatWaktu: 12, totalLewat: 15),
          closeTo(80.0, 0.001));
    });

    test('Stok berkurang per dosis & batas aman', () {
      // Simulasi: stok 7, dosis 1 -> setelah diminum stok 6 -> floor(6/3)=2 tetap menipis
      const stok = 7.0;
      const sesudah = stok - 1;
      expect(sisaHariPenuh(stok: sesudah, frekuensi: 3, dosisPerMinum: 1), 2);
    });
  });
}
