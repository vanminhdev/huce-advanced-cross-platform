import 'c11.dart';
import 'c12b.dart' show SanPhamModel;

abstract interface class BangSanPham {
  Future<void> xoaHet();
  Future<void> ghi(SanPhamModel m);
}

class KhoSanPhamLoi {
  KhoSanPhamLoi(this._taiVe, this._cucBo);
  final Future<List<SanPhamModel>> Function() _taiVe;
  final BangSanPham _cucBo;

  Future<KetQua<List<SanPhamModel>>> danhSach() async {
    try {
      final ds = await _taiVe();
      await _cucBo.xoaHet();
      for (final m in ds) {
        await _cucBo.ghi(m);
      }
      return ThanhCong(ds);
    } catch (_) {
      return const ThatBai(MatKetNoi());
    }
  }
}
