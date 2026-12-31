import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sach/c06.dart' show SanPham;
import 'package:sach/c15b.dart';
import 'package:sach/c16b.dart';

class _Ve extends CustomPainter {
  _Ve({super.repaint});
  int lan = 0;
  @override
  void paint(Canvas c, Size s) => lan++;
  @override
  bool shouldRepaint(_Ve o) => false;
}
class _Bao implements BaoLoi {
  final l = <(Object, bool)>[];
  @override
  Future<void> gui(Object loi, StackTrace? vet, {required bool nang}) async => l.add((loi, nang));
}

void main() {
  test('15 lọc', () => expect(locSanPham([SanPham(id: 1, ten: 'Bút', gia: 1, capNhatLuc: DateTime(2026))], 'BÚT'), hasLength(1)));
  test('15 trung bình', () => expect((95 * 8 + 5 * 60) / 100, 10.6));
  testWidgets('15 select', (t) async {
    final g = GioHang();
    await t.pumpWidget(MaterialApp(home: ChangeNotifierProvider.value(value: g, child: const Column(children: [SoLuongRong(), SoLuongHep()]))));
    final (a, b) = (SoLuongRong.soLanDung, SoLuongHep.soLanDung);
    for (var i = 0; i < 10; i++) { g.doiGhiChu('$i'); await t.pump(); }
    expect((SoLuongRong.soLanDung - a, SoLuongHep.soLanDung - b), (10, 0));
    g.them(); await t.pump();
    expect(SoLuongHep.soLanDung - b, 1);
  });
  testWidgets('15 RepaintBoundary', (t) async {
    final k = ValueNotifier(0);
    final nen = _Ve(); final kim = _Ve(repaint: k);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: DongHoTrenNen(nen: nen, kim: kim)));
    final (a, b) = (nen.lan, kim.lan);
    for (var i = 0; i < 5; i++) { k.value++; await t.pump(); }
    expect((nen.lan - a, kim.lan - b), (0, 5));
    // Không có ranh giới: nền vẽ lại theo kim.
    final nen2 = _Ve(); final kim2 = _Ve(repaint: k);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Stack(children: [CustomPaint(painter: nen2, size: const Size(9, 9)), CustomPaint(painter: kim2, size: const Size(9, 9))])));
    final c = nen2.lan;
    k.value++; await t.pump();
    expect(nen2.lan - c, 1);
  });
  testWidgets('15 đệm ảnh, ảnh nhỏ', (t) async {
    final ic = PaintingBinding.instance.imageCache;
    expect((ic.maximumSize, ic.maximumSizeBytes), (1000, 100 << 20));
    cauHinhDemAnh(mayYeu: true);
    expect(ic.maximumSizeBytes, 40 << 20);
    cauHinhDemAnh(mayYeu: false);
    await t.pumpWidget(MediaQuery(data: const MediaQueryData(devicePixelRatio: 3), child: AnhNho(anh: MemoryImage(Uint8List(0)))));
    final r = t.widget<Image>(find.byType(Image)).image as ResizeImage;
    expect(r.width, 216);
    t.takeException();
    expect(216 * 162 * 4, 139968);
  });
  testWidgets('15 khởi động', (t) async {
    final l = <String>[];
    await khoiDongNhanh(docCaiDat: () async => l.add('cai'), viecPhu: () async => l.add('phu'), ungDung: Builder(builder: (_) { l.add('dung'); return const SizedBox(); }));
    await t.pump();
    expect(l, ['cai', 'dung', 'phu']);
  });
  test('16 cấu hình', () {
    expect(CauHinhApp.tuBienDich, throwsStateError);
    expect(() => CauHinhApp(diaChiApi: 'http://a.vn', moiTruong: 'prod'), throwsStateError);
    expect(CauHinhApp(diaChiApi: 'https://a.vn', moiTruong: 'prod').moiTruong, 'prod');
  });
  testWidgets('16 báo lỗi hai đường', (t) async {
    final cu = FlutterError.onError; final cuP = PlatformDispatcher.instance.onError; final cuIn = FlutterError.presentError;
    FlutterError.presentError = (_) {};
    final b = _Bao();
    ganBaoLoi(b);
    await t.pumpWidget(Builder(builder: (_) => throw StateError('dung')));
    PlatformDispatcher.instance.onError!(StateError('bdb'), StackTrace.empty);
    FlutterError.onError = cu; PlatformDispatcher.instance.onError = cuP; FlutterError.presentError = cuIn;
    expect(b.l.map((e) => e.$2), [false, true]);
  });
  test('16 phiên bản', () {
    YeuCauCapNhat k(int h) => kiemTraPhienBan(hienTai: h, toiThieu: 5, moiNhat: 9);
    expect([k(4), k(5), k(9)], [YeuCauCapNhat.batBuoc, YeuCauCapNhat.nenCapNhat, YeuCauCapNhat.khong]);
    expect('1.10.0'.compareTo('1.9.0') < 0, true);
  });
}
