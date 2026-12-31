import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'c01.dart';

class TrangChu {
  TrangChu(this.nguoiDung, this.sanPham);
  final String nguoiDung;
  final List<SanPham> sanPham;
}

Future<String> layNguoiDung() async => 'An';
Future<List<SanPham>> laySanPham() async => const [SanPham(id: 1, ten: 'Bút', gia: 5)];

Future<TrangChu> taiTrangChu() async {
  final (nguoiDung, sanPham) = await (layNguoiDung(), laySanPham()).wait;
  return TrangChu(nguoiDung, sanPham);
}

abstract interface class SanPhamApi {
  Future<List<SanPham>> tim(String s);
}

class TimKiem {
  TimKiem(this._api) {
    _dangKy = _tuKhoa.stream.listen(_khiGo);
  }
  final SanPhamApi _api;
  final _tuKhoa = StreamController<String>();
  final _ketQua = StreamController<List<SanPham>>.broadcast();
  late final StreamSubscription<String> _dangKy;
  Timer? _hen;
  int _lan = 0;

  Stream<List<SanPham>> get ketQua => _ketQua.stream;
  void go(String s) => _tuKhoa.add(s);

  void _khiGo(String s) {
    _hen?.cancel();
    _hen = Timer(const Duration(milliseconds: 300), () async {
      final lan = ++_lan;
      try {
        final ds = await _api.tim(s);
        if (lan == _lan && !_ketQua.isClosed) _ketQua.add(ds);
      } catch (e, st) {
        if (lan == _lan && !_ketQua.isClosed) _ketQua.addError(e, st);
      }
    });
  }

  Future<void> dong() async {
    _hen?.cancel();
    await _dangKy.cancel();
    await _tuKhoa.close();
    await _ketQua.close();
  }
}

List<SanPham> phanTichJson(String s) =>
    [for (final j in jsonDecode(s) as List) SanPham.fromJson(j as Map<String, dynamic>)];

Future<List<SanPham>> trongIsolate(String chuoiLon) async {
final sanPham = await Isolate.run(() => phanTichJson(chuoiLon));
  return sanPham;
}
