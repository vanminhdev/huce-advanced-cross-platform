import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:material_ui/material_ui.dart';

import 'c01.dart';

Future<void> thuTu(void Function(String) ghi) async {
  Future<void> con() async {
    ghi('con bắt đầu');
    await null;
    ghi('con tiếp tục');
  }

  ghi('trước khi gọi');
  final f = con();
  ghi('sau khi gọi');
  await f;
  ghi('kết thúc');
}

Future<String> docHoSo(Future<String> Function() tai) async {
  try {
    return await tai().timeout(const Duration(seconds: 3));
  } on TimeoutException {
    return 'Máy chủ phản hồi chậm';
  } on FormatException catch (e) {
    return 'Dữ liệu sai: ${e.message}';
  } finally {
    // luôn chạy: tắt trạng thái đang tải, đóng tài nguyên
  }
}

Future<List<R>> chayGioiHan<T, R>(
  List<T> dauVao,
  Future<R> Function(T) viec, {
  int soLuong = 4,
}) async {
  final kq = List<R?>.filled(dauVao.length, null);
  var tiep = 0;

  Future<void> tho() async {
    while (tiep < dauVao.length) {
      final i = tiep++;
      kq[i] = await viec(dauVao[i]);
    }
  }

  await Future.wait([for (var k = 0; k < soLuong; k++) tho()]);
  return kq.cast<R>();
}

Stream<SanPham> moiSanPham(
  Future<List<SanPham>> Function(int trang) taiTrang,
) async* {
  for (var trang = 0; ; trang++) {
    final ds = await taiTrang(trang);
    if (ds.isEmpty) return;
    yield* Stream.fromIterable(ds);
  }
}

Future<SanPham?> timRe(Stream<SanPham> ds, int tran) async {
  await for (final sp in ds) {
    if (sp.gia <= tran) return sp;
  }
  return null;
}

class GiaTrucTiep extends StatefulWidget {
  const GiaTrucTiep({super.key, required this.moKenh});
  final Stream<int> Function() moKenh;

  @override
  State<GiaTrucTiep> createState() => _GiaTrucTiepState();
}

class _GiaTrucTiepState extends State<GiaTrucTiep> {
  late final Stream<int> _gia = widget.moKenh();

  @override
  Widget build(BuildContext context) => StreamBuilder<int>(
        stream: _gia,
        builder: (_, kq) => switch (kq) {
          AsyncSnapshot(hasError: true) => const Text('Mất kết nối'),
          AsyncSnapshot(:final data?) => Text('$data đ'),
          _ => const CircularProgressIndicator(),
        },
      );
}

class ThoPhanTich {
  ThoPhanTich._(this._gui, this._isolate);
  final SendPort _gui;
  final Isolate _isolate;

  static Future<ThoPhanTich> tao() async {
    final nhan = ReceivePort();
    final isolate = await Isolate.spawn(_vongLap, nhan.sendPort);
    return ThoPhanTich._(await nhan.first as SendPort, isolate);
  }

  Future<int> demPhanTu(String json) async {
    final traLoi = ReceivePort();
    _gui.send((json, traLoi.sendPort));
    return await traLoi.first as int;
  }

  void dong() => _isolate.kill();

  static void _vongLap(SendPort chinh) {
    final nhan = ReceivePort();
    chinh.send(nhan.sendPort);
    nhan.listen((tin) {
      final (json, traLoi) = tin as (String, SendPort);
      traLoi.send((jsonDecode(json) as List).length);
    });
  }
}
