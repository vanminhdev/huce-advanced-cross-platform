/// Tầng Domain: thực thể, ca sử dụng, giao diện repository.
library;

class SanPham {
  const SanPham({
    required this.id,
    required this.ten,
    required this.gia,
    required this.tonKho,
  });
  final int id;
  final String ten;
  final int gia;
  final int tonKho;

  bool get conHang => tonKho > 0;
}

class DongGio {
  const DongGio(this.sanPham, this.soLuong);
  final SanPham sanPham;
  final int soLuong;
}

class GioHang {
  const GioHang([this.dong = const []]);
  final List<DongGio> dong;

  static const nguongMienPhi = 300000;
  static const phiCoDinh = 30000;

  int get tamTinh =>
      dong.fold(0, (t, d) => t + d.sanPham.gia * d.soLuong);
  int get phiGiao =>
      dong.isEmpty || tamTinh >= nguongMienPhi ? 0 : phiCoDinh;
  int get tong => tamTinh + phiGiao;

  int soLuong(int id) => dong
      .where((d) => d.sanPham.id == id)
      .fold(0, (t, d) => t + d.soLuong);

  KetQua<GioHang> them(SanPham sp) {
    final moi = soLuong(sp.id) + 1;
    if (moi > sp.tonKho) return ThatBai(HetHang(sp.ten));
    return ThanhCong(GioHang([
      for (final d in dong)
        if (d.sanPham.id == sp.id) DongGio(sp, moi) else d,
      if (moi == 1) DongGio(sp, 1),
    ]));
  }

  GioHang bot(int id) => GioHang([
        for (final d in dong)
          if (d.sanPham.id != id)
            d
          else if (d.soLuong > 1)
            DongGio(d.sanPham, d.soLuong - 1),
      ]);
}

class DonHang {
  const DonHang(this.id, this.tong);
  final int id;
  final int tong;
}

abstract interface class SanPhamRepository {
  Stream<List<SanPham>> theoDoi();
  Future<KetQua<void>> lamMoi();
}

abstract interface class DonHangRepository {
  Future<KetQua<DonHang>> tao(GioHang gio, String tinh);
}

class DatHang {
  const DatHang(this._repo);
  final DonHangRepository _repo;

  static const vungGiao = {'Hà Nội', 'Bắc Ninh', 'Hưng Yên'};

  Future<KetQua<DonHang>> call(GioHang gio, String tinh) async {
    final t = tinh.trim();
    if (gio.dong.isEmpty) return const ThatBai(GioTrong());
    if (!vungGiao.contains(t)) return ThatBai(NgoaiVungGiao(t));
    return _repo.tao(gio, t);
  }
}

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

sealed class LoiUngDung {
  const LoiUngDung();
}

class GioTrong extends LoiUngDung {
  const GioTrong();
}

class HetHang extends LoiUngDung {
  const HetHang(this.ten);
  final String ten;
}

class NgoaiVungGiao extends LoiUngDung {
  const NgoaiVungGiao(this.tinh);
  final String tinh;
}

class MatKetNoi extends LoiUngDung {
  const MatKetNoi();
}

class LoiMayChu extends LoiUngDung {
  const LoiMayChu();
}

String thongBao(LoiUngDung loi) => switch (loi) {
      GioTrong() => 'Giỏ hàng chưa có sản phẩm',
      HetHang(:final ten) => '$ten không còn đủ hàng',
      NgoaiVungGiao(:final tinh) => 'Chưa giao hàng đến $tinh',
      MatKetNoi() => 'Không có kết nối mạng',
      LoiMayChu() => 'Máy chủ gặp sự cố, thử lại sau',
    };
