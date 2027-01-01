import 'package:mien/mien.dart';

class SanPhamModel {
  const SanPhamModel(this.id, this.tenSanPham, this.giaBan, this.soLuongTon);

  factory SanPhamModel.fromJson(Map<String, dynamic> j) => SanPhamModel(
        j['id'] as int,
        j['ten_san_pham'] as String,
        j['gia_ban'] as int,
        j['so_luong_ton'] as int? ?? 0,
      );

  final int id;
  final String tenSanPham;
  final int giaBan;
  final int soLuongTon;

  SanPham toEntity() => SanPham(
        id: id,
        ten: tenSanPham.trim(),
        gia: giaBan,
        tonKho: soLuongTon,
      );
}
