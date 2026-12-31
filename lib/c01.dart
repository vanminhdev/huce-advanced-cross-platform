class SanPham {
  const SanPham({required this.id, required this.ten, required this.gia})
      : assert(gia >= 0);

  final int id;
  final String ten;
  final int gia;

  factory SanPham.fromJson(Map<String, dynamic> j) => SanPham(
        id: j['id'] as int,
        ten: j['ten'] as String,
        gia: j['gia'] as int,
      );

  SanPham copyWith({String? ten, int? gia}) =>
      SanPham(id: id, ten: ten ?? this.ten, gia: gia ?? this.gia);
}

sealed class KetQua<T> {
  const KetQua();
}
class ThanhCong<T> extends KetQua<T> {
  const ThanhCong(this.duLieu);
  final T duLieu;
}
class ThatBai<T> extends KetQua<T> {
  const ThatBai(this.thongBao);
  final String thongBao;
}

String moTa(KetQua<List<SanPham>> kq) => switch (kq) {
      ThanhCong(duLieu: []) => 'Không có sản phẩm',
      ThanhCong(:final duLieu) => '${duLieu.length} sản phẩm',
      ThatBai(:final thongBao) => 'Lỗi: $thongBao',
    };

(int, int) nhoLonNhat(List<int> a) =>
    (a.reduce((x, y) => x < y ? x : y), a.reduce((x, y) => x > y ? x : y));
