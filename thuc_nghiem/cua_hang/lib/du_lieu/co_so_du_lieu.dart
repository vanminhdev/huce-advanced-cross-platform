import 'package:drift/drift.dart';

part 'co_so_du_lieu.g.dart';

@DataClassName('DongSanPham')
class SanPhams extends Table {
  IntColumn get id => integer()();
  TextColumn get ten => text()();
  IntColumn get gia => integer()();
  IntColumn get ton => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [SanPhams])
class CoSoDuLieu extends _$CoSoDuLieu {
  CoSoDuLieu(super.e);

  @override
  int get schemaVersion => 1;
}
