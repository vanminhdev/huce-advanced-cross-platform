import 'package:drift/drift.dart';

part 'c06_v2.g.dart';

class SanPhams extends Table {
  IntColumn get id => integer()();
  TextColumn get ten => text().withLength(min: 1, max: 200)();
  IntColumn get gia => integer().check(gia.isBiggerOrEqualValue(0))();
  DateTimeColumn get capNhatLuc => dateTime()();
  BoolColumn get yeuThich => boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [SanPhams])
class CoSoDuLieu2 extends _$CoSoDuLieu2 {
  CoSoDuLieu2(super.e);

@override
int get schemaVersion => 2;

@override
MigrationStrategy get migration => MigrationStrategy(
      onCreate: (m) => m.createAll(),
      onUpgrade: (m, tu, den) async {
        if (tu < 2) {
          await m.addColumn(sanPhams, sanPhams.yeuThich);
        }
      },
      beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
    );
}
