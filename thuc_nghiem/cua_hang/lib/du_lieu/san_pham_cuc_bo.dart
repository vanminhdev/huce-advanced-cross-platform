import 'package:drift/drift.dart';

import 'co_so_du_lieu.dart';
import 'san_pham_model.dart';

class SanPhamCucBo {
  SanPhamCucBo(this._db);
  final CoSoDuLieu _db;

  Stream<List<SanPhamModel>> theoDoi() =>
      (_db.select(_db.sanPhams)..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch()
          .map((ds) => [
                for (final d in ds) SanPhamModel(d.id, d.ten, d.gia, d.ton),
              ]);

  Future<void> thayTatCa(List<SanPhamModel> ds) => _db.transaction(() async {
        await _db.delete(_db.sanPhams).go();
        await _db.batch((b) => b.insertAll(_db.sanPhams, [
              for (final m in ds)
                SanPhamsCompanion.insert(
                  id: Value(m.id),
                  ten: m.tenSanPham,
                  gia: m.giaBan,
                  ton: m.soLuongTon,
                ),
            ]));
      });
}
