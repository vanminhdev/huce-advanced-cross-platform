class DongGio {
  const DongGio(this.gia, this.soLuong);
  final int gia, soLuong;
}
class DiaChi {
  const DiaChi(this.tinh, {required this.trongVungGiao});
  final String tinh;
  final bool trongVungGiao;
}
class DonHangEntity {
  const DonHangEntity(this.id);
  final int id;
}

class GioHangEntity {
  const GioHangEntity(this.dong);
  final List<DongGio> dong;

  int get tamTinh => dong.fold(0, (t, d) => t + d.gia * d.soLuong);
  int get phiGiao => tamTinh >= 300000 || dong.isEmpty ? 0 : 30000;
  int get tong => tamTinh + phiGiao;
}

abstract interface class DonHangRepository {
  Future<KetQua<DonHangEntity>> tao(GioHangEntity gio, DiaChi diaChi);
}

class DatHang {
  const DatHang(this._repo);
  final DonHangRepository _repo;

  Future<KetQua<DonHangEntity>> call(GioHangEntity gio, DiaChi dc) async {
    if (gio.dong.isEmpty) return const ThatBai(GioTrong());
    if (!dc.trongVungGiao) return ThatBai(NgoaiVungGiao(dc.tinh));
    return _repo.tao(gio, dc);
  }
}

sealed class LoiUngDung {
  const LoiUngDung();
}
class GioTrong extends LoiUngDung {
  const GioTrong();
}
class NgoaiVungGiao extends LoiUngDung {
  const NgoaiVungGiao(this.tinh);
  final String tinh;
}
class MatKetNoi extends LoiUngDung {
  const MatKetNoi();
}
// HetPhien và LoiMayChu khai báo tương tự

sealed class KetQua<T> {
  const KetQua();
}
class ThanhCong<T> extends KetQua<T> {
  const ThanhCong(this.duLieu);
  final T duLieu;
}
class ThatBai<T> extends KetQua<T> {
  const ThatBai(this.loi);
  final LoiUngDung loi;
}

class HetPhien extends LoiUngDung {
  const HetPhien();
}
class LoiMayChu extends LoiUngDung {
  const LoiMayChu();
}

abstract interface class KhoDon {
  Future<DonHang> tim(int id);
  Future<void> luu(DonHang d);
}
abstract interface class KhoDiem {
  Future<void> hoanDiem(int donId);
}

extension type const Email._(String giaTri) {
  static Email? tao(String s) {
    final t = s.trim().toLowerCase();
    final hopLe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
    return hopLe ? Email._(t) : null;
  }
}

class KhoangGia {
  KhoangGia(this.tu, this.den) {
    if (tu < 0 || den < tu) {
      throw ArgumentError('Khoảng giá không hợp lệ: $tu đến $den');
    }
  }
  final int tu;
  final int den;

  bool chua(int gia) => gia >= tu && gia <= den;
}

enum TrangThaiDon { moi, daXacNhan, dangGiao, daGiao, daHuy }

class DonHang {
  const DonHang({
    required this.id,
    required this.taoLuc,
    this.trangThai = TrangThaiDon.moi,
  });
  final int id;
  final DateTime taoLuc;
  final TrangThaiDon trangThai;

  static const _buocTiep = {
    TrangThaiDon.moi: {TrangThaiDon.daXacNhan, TrangThaiDon.daHuy},
    TrangThaiDon.daXacNhan: {TrangThaiDon.dangGiao, TrangThaiDon.daHuy},
    TrangThaiDon.dangGiao: {TrangThaiDon.daGiao},
  };

  bool chuyenDuoc(TrangThaiDon moi) =>
      _buocTiep[trangThai]?.contains(moi) ?? false;

  KetQua<DonHang> chuyen(TrangThaiDon moi) => chuyenDuoc(moi)
      ? ThanhCong(DonHang(id: id, taoLuc: taoLuc, trangThai: moi))
      : ThatBai(ChuyenSai(trangThai, moi));
}

class ChuyenSai extends LoiUngDung {
  const ChuyenSai(this.tu, this.den);
  final TrangThaiDon tu;
  final TrangThaiDon den;
}

class HuyDon {
  const HuyDon(this._don, this._diem, this._gio);
  final KhoDon _don;
  final KhoDiem _diem;
  final DateTime Function() _gio;

  Future<KetQua<DonHang>> call(int id) async {
    final don = await _don.tim(id);
    if (_gio().difference(don.taoLuc) > const Duration(hours: 24)) {
      return const ThatBai(QuaHanHuy());
    }
    switch (don.chuyen(TrangThaiDon.daHuy)) {
      case ThatBai(:final loi):
        return ThatBai(loi);
      case ThanhCong(duLieu: final daHuy):
        await _don.luu(daHuy);
        await _diem.hoanDiem(id);
        return ThanhCong(daHuy);
    }
  }
}

class QuaHanHuy extends LoiUngDung {
  const QuaHanHuy();
}

String thongBao(LoiUngDung loi) => switch (loi) {
      GioTrong() => 'Giỏ hàng chưa có sản phẩm',
      NgoaiVungGiao(:final tinh) => 'Chưa giao hàng đến $tinh',
      MatKetNoi() => 'Không có kết nối mạng',
      HetPhien() => 'Phiên đăng nhập đã hết hạn',
      LoiMayChu() => 'Máy chủ gặp sự cố, thử lại sau',
      QuaHanHuy() => 'Đơn đã quá 24 giờ nên không hủy được',
      ChuyenSai() => 'Đơn không còn ở trạng thái cho phép',
    };
