import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// Penyimpanan lokal (sqflite). Satu database `medisafe.db` v1.
class BasisData {
  BasisData._();
  static final BasisData instance = BasisData._();
  Database? _db;

  Future<Database> get db async {
    final d = _db;
    if (d != null) return d;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'medisafe.db'),
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
CREATE TABLE obat(
  id TEXT PRIMARY KEY, nama TEXT NOT NULL,
  dosisPerMinum REAL NOT NULL, satuanDosis TEXT NOT NULL,
  frekuensi INTEGER NOT NULL, lamaHari INTEGER NOT NULL,
  stokAwal REAL NOT NULL, stokSaatIni REAL NOT NULL,
  dibuatPada TEXT NOT NULL)''');
        await d.execute('''
CREATE TABLE jadwal(
  id TEXT PRIMARY KEY, obatId TEXT NOT NULL, namaObat TEXT NOT NULL,
  dosis REAL NOT NULL, jadwalPada TEXT NOT NULL, ditandaiPada TEXT,
  FOREIGN KEY(obatId) REFERENCES obat(id) ON DELETE CASCADE)''');
        await d.execute(
            'CREATE INDEX idx_jadwal_obat ON jadwal(obatId)');
        await d.execute(
            'CREATE INDEX idx_jadwal_waktu ON jadwal(jadwalPada)');
      },
    );
    return _db!;
  }

  Future<void> simpanObat(Obat o) async {
    final d = await db;
    await d.insert('obat', o.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> hapusObat(String id) async {
    final d = await db;
    await d.delete('jadwal', where: 'obatId = ?', whereArgs: [id]);
    await d.delete('obat', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> ubahStok(String id, double stokBaru) async {
    final d = await db;
    await d.update('obat', {'stokSaatIni': stokBaru},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Obat>> daftarObat() async {
    final d = await db;
    final rows =
        await d.query('obat', orderBy: 'dibuatPada DESC');
    return rows.map(Obat.fromMap).toList();
  }

  Future<void> simpanBanyakJadwal(List<Jadwal> list) async {
    final d = await db;
    final batch = d.batch();
    for (final j in list) {
      batch.insert('jadwal', j.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<void> tandaiJadwal(String id, DateTime? pada) async {
    final d = await db;
    await d.update(
        'jadwal', {'ditandaiPada': pada?.toIso8601String()},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Jadwal>> daftarJadwal() async {
    final d = await db;
    final rows =
        await d.query('jadwal', orderBy: 'jadwalPada ASC');
    return rows.map(Jadwal.fromMap).toList();
  }

  Future<void> tutup() async {
    await _db?.close();
    _db = null;
  }
}
