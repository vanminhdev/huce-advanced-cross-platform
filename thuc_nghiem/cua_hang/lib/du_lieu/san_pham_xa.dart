import 'package:dio/dio.dart';

import 'san_pham_model.dart';

class SanPhamXa {
  SanPhamXa(this._dio);
  final Dio _dio;

  Future<List<SanPhamModel>> danhSach() async {
    final r = await _dio.get<List<dynamic>>('/san-pham');
    return [
      for (final j in r.data ?? const [])
        SanPhamModel.fromJson(j as Map<String, dynamic>),
    ];
  }
}
