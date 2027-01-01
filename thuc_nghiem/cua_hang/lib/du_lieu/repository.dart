import 'package:dio/dio.dart';
import 'package:mien/mien.dart';

import 'san_pham_cuc_bo.dart';
import 'san_pham_xa.dart';

LoiUngDung doiLoi(DioException e) => switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const MatKetNoi(),
      _ => const LoiMayChu(),
    };

class SanPhamRepositoryImpl implements SanPhamRepository {
  SanPhamRepositoryImpl(this._xa, this._cucBo);
  final SanPhamXa _xa;
  final SanPhamCucBo _cucBo;

  @override
  Stream<List<SanPham>> theoDoi() =>
      _cucBo.theoDoi().map((ds) => [for (final m in ds) m.toEntity()]);

  @override
  Future<KetQua<void>> lamMoi() async {
    try {
      await _cucBo.thayTatCa(await _xa.danhSach());
      return const ThanhCong(null);
    } on DioException catch (e) {
      return ThatBai(doiLoi(e));
    }
  }
}

class DonHangRepositoryImpl implements DonHangRepository {
  DonHangRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<KetQua<DonHang>> tao(GioHang gio, String tinh) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>('/don-hang', data: {
        'tinh': tinh,
        'dong': [
          for (final d in gio.dong)
            {'san_pham_id': d.sanPham.id, 'so_luong': d.soLuong},
        ],
      });
      return ThanhCong(DonHang(r.data!['id'] as int, r.data!['tong'] as int));
    } on DioException catch (e) {
      return ThatBai(doiLoi(e));
    }
  }
}
