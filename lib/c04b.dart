import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'c04.dart';

part 'c04b.freezed.dart';
part 'c04b.g.dart';

Future<void> kiemThuLaySanPham() async {
  final client = MockClient((yc) async {
    expect(yc.url.queryParameters['trang'], '0');
    return http.Response.bytes(
      utf8.encode('[{"id": 1, "ten": "Bút chì", "gia": 5000}]'),
      200,
    );
  });

  final ds = await laySanPham(client);

  expect(ds.single.ten, 'Bút chì');
}

enum LoaiThanhToan {
  @JsonValue('tien_mat')
  tienMat,
  @JsonValue('chuyen_khoan')
  chuyenKhoan,
  khongRo,
}

@freezed
abstract class ThanhToan with _$ThanhToan {
  const factory ThanhToan({
    @JsonKey(unknownEnumValue: LoaiThanhToan.khongRo)
    required LoaiThanhToan loai,
    @JsonKey(name: 'so_tien') required int soTien,
  }) = _ThanhToan;

  factory ThanhToan.fromJson(Map<String, dynamic> json) =>
      _$ThanhToanFromJson(json);
}

Dio taoDio(String diaChi, KhoPhien phien) {
  final chung = BaseOptions(
    baseUrl: diaChi,
    connectTimeout: const Duration(seconds: 5),
    sendTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  );
  return Dio(chung)
    ..interceptors.add(XacThucInterceptor(Dio(chung), phien))
    ..interceptors.add(NhatKyInterceptor());
}

class NhatKyInterceptor extends Interceptor {
  final List<String> dong = [];

  @override
  void onResponse(Response<dynamic> r, ResponseInterceptorHandler h) {
    dong.add('${r.requestOptions.method} ${r.realUri.path} '
        '${r.statusCode}');
    h.next(r);
  }
}

class TimKiemApi {
  TimKiemApi(this._dio);
  final Dio _dio;
  CancelToken? _dangChay;

  Future<List<dynamic>?> tim(String tuKhoa) async {
    _dangChay?.cancel();
    final the = _dangChay = CancelToken();
    try {
      final r = await _dio.get<List<dynamic>>(
        '/san-pham',
        queryParameters: {'q': tuKhoa},
        cancelToken: the,
      );
      return r.data;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return null;
      rethrow;
    }
  }
}

Duration thoiGianCho(int lan, Random rd) {
  final tran = 500 * pow(2, lan).toInt();
  return Duration(milliseconds: tran ~/ 2 + rd.nextInt(tran ~/ 2));
}

Future<T> thuLai<T>(
  Future<T> Function() viec, {
  required bool Function(Object loi) tamThoi,
  int toiDa = 3,
  Duration Function(int lan)? cho,
}) async {
  final rd = Random();
  for (var lan = 0; ; lan++) {
    try {
      return await viec();
    } catch (e) {
      if (lan + 1 >= toiDa || !tamThoi(e)) rethrow;
      await Future<void>.delayed(cho?.call(lan) ?? thoiGianCho(lan, rd));
    }
  }
}

class TaiTheoTrang<T> {
  TaiTheoTrang(this._taiTrang);
  final Future<(List<T>, String?)> Function(String? conTro) _taiTrang;

  final List<T> muc = [];
  String? _conTro;
  bool _het = false;
  Future<void>? _dangTai;

  bool get het => _het;

  Future<void> taiThem() {
    if (_het) return Future.value();
    return _dangTai ??= _tai().whenComplete(() => _dangTai = null);
  }

  Future<void> _tai() async {
    final (moi, tiep) = await _taiTrang(_conTro);
    muc.addAll(moi);
    _conTro = tiep;
    _het = tiep == null;
  }
}
