import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cua_hang/du_lieu/co_so_du_lieu.dart';
import 'package:cua_hang/du_lieu/san_pham_cuc_bo.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mien/mien.dart';

const but = SanPham(id: 1, ten: 'Bút', gia: 100000, tonKho: 3);
const vo = SanPham(id: 2, ten: 'Vở', gia: 50000, tonKho: 0);

Future<SanPhamCucBo> taoCucBo() async => SanPhamCucBo(CoSoDuLieu(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ));

class SanPhamRepoGia implements SanPhamRepository {
  SanPhamRepoGia([this.ds = const [but, vo]]);
  final List<SanPham> ds;
  KetQua<void> ketQua = const ThanhCong(null);
  int soLanTai = 0;
  final _c = StreamController<List<SanPham>>.broadcast();

  @override
  Stream<List<SanPham>> theoDoi() => _c.stream;
  @override
  Future<KetQua<void>> lamMoi() async {
    soLanTai++;
    if (ketQua is ThanhCong) _c.add(ds);
    return ketQua;
  }
}

class DonHangRepoGia implements DonHangRepository {
  KetQua<DonHang> ketQua = const ThanhCong(DonHang(9, 130000));
  int soLan = 0;
  Completer<void>? cho;
  @override
  Future<KetQua<DonHang>> tao(GioHang gio, String tinh) async {
    soLan++;
    await cho?.future;
    return ketQua;
  }
}

/// Máy chủ giả ở mức HTTP: trả JSON đúng hợp đồng của máy chủ thật.
class MayChuGia implements HttpClientAdapter {
  bool matMang = false;
  final yeuCau = <String>[];

  static const jsonSanPham =
      '[{"id":1,"ten_san_pham":"Bút","gia_ban":100000,"so_luong_ton":3},'
      '{"id":2,"ten_san_pham":"Vở","gia_ban":50000,"so_luong_ton":0}]';

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body,
      Future<void>? huy) async {
    yeuCau.add('${o.method} ${o.path}');
    if (matMang) {
      throw DioException.connectionError(requestOptions: o, reason: 'mất mạng');
    }
    return switch ('${o.method} ${o.path}') {
      'GET /san-pham' => _json(200, jsonSanPham),
      'POST /don-hang' => _json(201, jsonEncode({'id': 9, 'tong': 130000})),
      _ => _json(404, '{}'),
    };
  }

  ResponseBody _json(int ma, String s) => ResponseBody.fromString(s, ma,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      });

  @override
  void close({bool force = false}) {}
}

Dio taoDio(MayChuGia m) =>
    Dio(BaseOptions(baseUrl: 'http://cua-hang.test'))..httpClientAdapter = m;
