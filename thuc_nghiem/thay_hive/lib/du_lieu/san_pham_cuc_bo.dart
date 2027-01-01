import 'package:hive_ce/hive.dart';

import 'san_pham_model.dart';

class SanPhamCucBo {
  SanPhamCucBo(this._hop);
  final Box<Map<dynamic, dynamic>> _hop;

  List<SanPhamModel> _doc() => [
        for (final m in _hop.values)
          SanPhamModel(
            m['id'] as int,
            m['ten'] as String,
            m['gia'] as int,
            m['ton'] as int,
          ),
      ];

  Stream<List<SanPhamModel>> theoDoi() async* {
    yield _doc();
    yield* _hop.watch().map((_) => _doc());
  }

  Future<void> thayTatCa(List<SanPhamModel> ds) async {
    final moi = {for (final m in ds) m.id};
    await _hop.deleteAll(_hop.keys.where((k) => !moi.contains(k)).toList());
    await _hop.putAll({
      for (final m in ds)
        m.id: {
          'id': m.id,
          'ten': m.tenSanPham,
          'gia': m.giaBan,
          'ton': m.soLuongTon,
        },
    });
  }
}
