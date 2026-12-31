import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:http/http.dart' as http;

import 'c01.dart';

part 'c04.freezed.dart';
part 'c04.g.dart';

Future<List<SanPham>> laySanPham(http.Client client) async {
  final uri = Uri.https('api.example.com', '/san-pham', {'trang': '0'});
  final res = await client.get(uri).timeout(const Duration(seconds: 10));
  if (res.statusCode != 200) {
    throw HttpException('Mã ${res.statusCode}', uri: uri);
  }
  final ds = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
  return [for (final j in ds) SanPham.fromJson(j as Map<String, dynamic>)];
}

enum TrangThai { moi, huy }

@freezed
abstract class DongHang with _$DongHang {
  const factory DongHang({required int sanPhamId, required int soLuong}) = _DongHang;
  factory DongHang.fromJson(Map<String, dynamic> json) => _$DongHangFromJson(json);
}

@freezed
abstract class DonHang with _$DonHang {
  const factory DonHang({
    required int id,
    @JsonKey(name: 'trang_thai') required TrangThai trangThai,
    @Default([]) List<DongHang> dongHang,
    DateTime? giaoLuc,
  }) = _DonHang;

  factory DonHang.fromJson(Map<String, dynamic> json) =>
      _$DonHangFromJson(json);
}

abstract interface class KhoPhien {
  Future<String?> get accessToken;
  Future<bool> lamMoi();
}

class XacThucInterceptor extends QueuedInterceptor {
  XacThucInterceptor(this._dioGuiLai, this._phien);
  final Dio _dioGuiLai;
  final KhoPhien _phien;

  @override
  Future<void> onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    final token = await _phien.accessToken;
    if (token != null) o.headers['Authorization'] = 'Bearer $token';
    h.next(o);
  }

  @override
  Future<void> onError(DioException e, ErrorInterceptorHandler h) async {
    final o = e.requestOptions;
    if (e.response?.statusCode != 401) return h.next(e);
    final token = await _phien.accessToken;
    if (token == null) return h.next(e);        // chưa đăng nhập
    // yêu cầu trước trong hàng đợi có thể đã cấp lại token
    final daCapLai = o.headers['Authorization'] != 'Bearer $token';
    if (!daCapLai && !await _phien.lamMoi()) return h.next(e);
    try {
      o.headers['Authorization'] = 'Bearer ${await _phien.accessToken}';
      h.resolve(await _dioGuiLai.fetch<dynamic>(o));
    } on DioException catch (loi) {
      h.next(loi);
    }
  }
}
