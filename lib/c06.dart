import 'package:drift/drift.dart';

part 'c06.g.dart';

class SanPhams extends Table {
  IntColumn get id => integer()();
  TextColumn get ten => text().withLength(min: 1, max: 200)();
  IntColumn get gia => integer().check(gia.isBiggerOrEqualValue(0))();
  DateTimeColumn get capNhatLuc => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [SanPhams])
class CoSoDuLieu extends _$CoSoDuLieu {
  CoSoDuLieu(super.e);

  @override
  int get schemaVersion => 1;

  Stream<List<SanPham>> theoDoi(String tuKhoa) =>
      (select(sanPhams)
            ..where((t) => t.ten.like('%$tuKhoa%'))
            ..orderBy([(t) => OrderingTerm.asc(t.ten)]))
          .watch();

  Future<void> luuTatCa(List<SanPhamsCompanion> ds) =>
      batch((b) => b.insertAllOnConflictUpdate(sanPhams, ds));
}
