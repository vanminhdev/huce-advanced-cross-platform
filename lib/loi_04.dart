import 'package:dio/dio.dart';

class DonHangApi {
  DonHangApi(this._dio);
  final Dio _dio;

  Future<List<dynamic>> tim(String tu, int trang) async {
    try {
      final r = await _dio.get<List<dynamic>>(
        '/don-hang?tu=$tu&trang=$trang',
      );
      return r.data!;
    } catch (_) {
      return [];
    }
  }

  Future<void> thanhToan(int id) async {
    for (var lan = 0; lan < 3; lan++) {
      try {
        await _dio.post<void>('/don-hang/$id/thanh-toan');
        return;
      } on DioException {
        continue;
      }
    }
  }
}
