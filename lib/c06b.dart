import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'c06b.g.dart';

class CaiDat {
  CaiDat(this._kho);
  final SharedPreferencesAsync _kho;

  Future<bool> cheDoToi() async =>
      await _kho.getBool('che_do_toi') ?? false;
  Future<void> datCheDoToi(bool bat) => _kho.setBool('che_do_toi', bat);
}

class KhoToken {
  KhoToken(this._kho);
  final FlutterSecureStorage _kho;

  Future<String?> doc() => _kho.read(key: 'refresh_token');
  Future<void> luu(String v) => _kho.write(key: 'refresh_token', value: v);
  Future<void> xoa() => _kho.delete(key: 'refresh_token');
}

class DonHangs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get khach => text()();
  DateTimeColumn get taoLuc => dateTime()();
}

@TableIndex(name: 'dong_theo_don', columns: {#donId})
class DongHangs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get donId =>
      integer().references(DonHangs, #id, onDelete: KeyAction.cascade)();
  TextColumn get ten => text()();
  IntColumn get gia => integer()();
  IntColumn get soLuong => integer()();
}

@DriftDatabase(tables: [DonHangs, DongHangs])
class CsdlDon extends _$CsdlDon {
  CsdlDon(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  Future<int> taoDon(String khach, List<(String, int, int)> dong) =>
      transaction(() async {
        final id = await into(donHangs).insert(DonHangsCompanion.insert(
          khach: khach,
          taoLuc: DateTime.now(),
        ));
        for (final (ten, gia, soLuong) in dong) {
          await into(dongHangs).insert(DongHangsCompanion.insert(
            donId: id, ten: ten, gia: gia, soLuong: soLuong));
        }
        return id;
      });

  Stream<List<(DonHang, int)>> theoDoiTong() {
    final tong = (dongHangs.gia * dongHangs.soLuong).sum();
    final q = select(donHangs).join([
      leftOuterJoin(dongHangs, dongHangs.donId.equalsExp(donHangs.id)),
    ])
      ..addColumns([tong])
      ..groupBy([donHangs.id])
      ..orderBy([OrderingTerm.desc(donHangs.id)]);
    return q.watch().map((ds) => [
          for (final d in ds) (d.readTable(donHangs), d.read(tong) ?? 0),
        ]);
  }
}

class GhiChus extends Table {
  TextColumn get id => text()();
  TextColumn get noiDung => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class ChoGuis extends Table {
  TextColumn get khoa => text()();
  TextColumn get thaoTac => text()();
  TextColumn get duLieu => text()();
  IntColumn get soLanThu => integer().withDefault(const Constant(0))();
  DateTimeColumn get taoLuc => dateTime()();

  @override
  Set<Column> get primaryKey => {khoa};
}

@DriftDatabase(tables: [GhiChus, ChoGuis])
class CsdlGhiChu extends _$CsdlGhiChu {
  CsdlGhiChu(super.e);

  @override
  int get schemaVersion => 1;

  Future<void> sua(String id, String noiDung, String khoa) =>
      transaction(() async {
        await into(ghiChus).insertOnConflictUpdate(
          GhiChusCompanion.insert(id: id, noiDung: noiDung));
        await into(choGuis).insert(ChoGuisCompanion.insert(
          khoa: khoa,
          thaoTac: 'sua',
          duLieu: jsonEncode({'id': id, 'noi_dung': noiDung}),
          taoLuc: DateTime.now(),
        ));
      });
}

Future<List<String>> tuKhoaGanDay(Box<String> hop, String moi) async {
  final cu = hop.values.where((s) => s != moi);
  final ds = [moi, ...cu].take(10).toList();
  await hop.clear();
  await hop.addAll(ds);
  return ds;
}
