import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:medisafe/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('id');
  });
  testWidgets('Beranda tampil dalam Bahasa Indonesia', (t) async {
    await t.pumpWidget(const ProviderScope(child: MediSafeApp()));
    await t.pumpAndSettle();
    expect(find.text('Beranda'), findsWidgets);
    expect(find.byKey(const Key('judul-jadwal-hari-ini')), findsOneWidget);
  });

  testWidgets('Navigasi bawah punya 4 tab', (t) async {
    await t.pumpWidget(const ProviderScope(child: MediSafeApp()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('nav-home')), findsOneWidget);
    expect(find.byKey(const Key('nav-obat')), findsOneWidget);
    expect(find.byKey(const Key('nav-jadwal')), findsOneWidget);
    expect(find.byKey(const Key('nav-riwayat')), findsOneWidget);
  });

  testWidgets('Form tambah obat: validasi nama wajib', (t) async {
    await t.pumpWidget(const ProviderScope(child: MediSafeApp()));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('nav-obat')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('btn-tambah-obat')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('field-nama')), findsOneWidget);
    expect(find.byKey(const Key('field-dosis')), findsOneWidget);
    expect(find.byKey(const Key('btn-simpan-obat')), findsOneWidget);
    // Form lebih panjang dari layar -> scroll ke tombol dulu
    await t.ensureVisible(find.byKey(const Key('btn-simpan-obat')));
    await t.pumpAndSettle();
    // Simpan tanpa nama -> error tampil
    await t.tap(find.byKey(const Key('btn-simpan-obat')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('error-form')), findsOneWidget);
  });
}
