import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sach/c01.dart';
import 'package:sach/c04.dart' show KhoPhien;
import 'package:sach/c04b.dart';
import 'package:sach/c05b.dart';
import 'package:sach/c06b.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _Phien implements KhoPhien {
  @override
  Future<String?> get accessToken async => 'bimat';
  @override
  Future<bool> lamMoi() async => false;
}

void main() {
  test('4 mock', kiemThuLaySanPham);
  test('4 enum lạ', () {
    expect(ThanhToan.fromJson({'loai': 'tien_mat', 'so_tien': 5, 'thua': 1}).loai, LoaiThanhToan.tienMat);
    expect(ThanhToan.fromJson({'loai': 'vi_moi', 'so_tien': 5}).loai, LoaiThanhToan.khongRo);
    expect(0.1 + 0.2 == 0.3, false);
  });
  group('4 Dio', () {
    late HttpServer s;
    setUp(() async {
      HttpOverrides.global = null;
      s = await HttpServer.bind('127.0.0.1', 0);
      s.listen((r) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        r.response.headers.contentType = ContentType.json;
        r.response.write('["${r.uri.queryParameters['q']}"]');
        await r.response.close();
      });
    });
    tearDown(() => s.close(force: true));
    test('hủy và nhật ký không lộ token', () async {
      final dio = taoDio('http://127.0.0.1:${s.port}', _Phien());
      final api = TimKiemApi(dio);
      final cu = api.tim('a');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final moi = api.tim('b');
      expect(await cu, isNull);
      expect(await moi, ['b']);
      final nk = dio.interceptors.whereType<NhatKyInterceptor>().single.dong;
      expect(nk, ['GET /san-pham 200']);
    });
  });
  test('4 thử lại', () async {
    for (var l = 0; l < 3; l++) {
      final ms = thoiGianCho(l, Random(1)).inMilliseconds;
      expect(ms, inInclusiveRange(250 * pow(2, l), 500 * pow(2, l)));
    }
    var n = 0;
    final kq = await thuLai(() async => ++n < 3 ? throw 'tam' : n, tamThoi: (_) => true, cho: (_) => Duration.zero);
    expect(kq, 3);
    n = 0;
    await expectLater(thuLai<int>(() async { n++; throw 'x'; }, tamThoi: (_) => false), throwsA('x'));
    expect(n, 1);
  });
  test('4 tải theo trang', () async {
    var goi = 0;
    var loi = false;
    final tt = TaiTheoTrang<int>((c) async {
      goi++;
      await Future<void>.delayed(Duration.zero);
      if (loi) throw 'mang';
      return c == null ? ([1, 2], 'k') : ([3], null);
    });
    await Future.wait([tt.taiThem(), tt.taiThem(), tt.taiThem()]);
    expect((goi, tt.muc.length), (1, 2));
    loi = true;
    await expectLater(tt.taiThem(), throwsA('mang'));
    loi = false;
    await tt.taiThem();
    expect((tt.muc.length, tt.het), (3, true));
    await tt.taiThem();
    expect(goi, 3);
  });

  test('5 thứ tự, lỗi, giới hạn', () async {
    final ra = <String>[];
    await thuTu(ra.add);
    expect(ra, ['trước khi gọi', 'con bắt đầu', 'sau khi gọi', 'con tiếp tục', 'kết thúc']);
    expect(await docHoSo(() async => throw const FormatException('x')), 'Dữ liệu sai: x');
    await expectLater(docHoSo(() async => throw StateError('')), throwsStateError);
    var dang = 0, dinh = 0;
    final kq = await chayGioiHan([for (var i = 0; i < 20; i++) i], (int i) async {
      dinh = max(dinh, ++dang);
      await Future<void>.delayed(Duration(milliseconds: i % 3));
      dang--;
      return i * 2;
    });
    expect((dinh, kq[7], kq.length), (4, 14, 20));
  });
  testWidgets('5 timeout', (t) async {
    final f = docHoSo(() => Completer<String>().future);
    await t.pump(const Duration(seconds: 4));
    expect(await f, 'Máy chủ phản hồi chậm');
  });
  test('5 async* dừng khi tìm thấy, stream quảng bá không lưu', () async {
    final trang = <int>[];
    Future<List<SanPham>> tai(int i) async {
      trang.add(i);
      return i > 5 ? [] : [SanPham(id: i, ten: '$i', gia: 100 - i * 10)];
    }
    expect((await timRe(moiSanPham(tai), 80))!.id, 2);
    expect(trang, [0, 1, 2]);
    expect(await moiSanPham(tai).length, 6);
    final c = StreamController<int>.broadcast()..add(1);
    final ra = <int>[];
    c.stream.listen(ra.add);
    c.add(2);
    await c.close();
    expect(ra, [2]);
  });
  testWidgets('5 StreamBuilder', (t) async {
    final c = StreamController<int>();
    await t.pumpWidget(MaterialApp(home: GiaTrucTiep(moKenh: () => c.stream)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    c.add(5);
    await t.pump();
    expect(find.text('5 đ'), findsOneWidget);
    c.addError('x');
    await t.pump();
    expect(find.text('Mất kết nối'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    expect(c.hasListener, false);
  });
  test('5 isolate thợ', () async {
    final t = await ThoPhanTich.tao();
    expect(await Future.wait([t.demPhanTu('[1,2]'), t.demPhanTu('[]')]), [2, 0]);
    t.dong();
  });

  test('6 khóa', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final cd = CaiDat(SharedPreferencesAsync());
    expect(await cd.cheDoToi(), false);
    await cd.datCheDoToi(true);
    expect(await cd.cheDoToi(), true);
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    final k = KhoToken(const FlutterSecureStorage());
    await k.luu('t');
    expect(await k.doc(), 't');
    await k.xoa();
    expect(await k.doc(), isNull);
  });
  test('6 quan hệ, giao dịch, tổng', () async {
    final db = CsdlDon(NativeDatabase.memory());
    final nhan = <List<int>>[];
    db.theoDoiTong().listen((d) => nhan.add([for (final x in d) x.$2]));
    final id = await db.taoDon('An', [('Bút', 5, 2), ('Vở', 10, 1)]);
    await db.taoDon('Bình', []);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(nhan.last, [0, 20]);
    await (db.delete(db.donHangs)..where((t) => t.id.equals(id))).go();
    expect(await db.select(db.dongHangs).get(), isEmpty);
    await expectLater(db.into(db.dongHangs).insert(DongHangsCompanion.insert(donId: 99, ten: 'x', gia: 1, soLuong: 1)), throwsA(anything));
    await db.close();
  });
  test('6 hàng đợi cùng giao dịch', () async {
    final db = CsdlGhiChu(NativeDatabase.memory());
    await db.sua('1', 'a', 'k1');
    await expectLater(db.sua('1', 'b', 'k1'), throwsA(anything));
    expect((await db.select(db.ghiChus).getSingle()).noiDung, 'a');
    expect((await db.select(db.choGuis).get()).length, 1);
    await db.close();
  });
  test('6 hive', () async {
    final d = Directory.systemTemp.createTempSync();
    Hive.init(d.path);
    final h = await Hive.openBox<String>('tk');
    await tuKhoaGanDay(h, 'a');
    await tuKhoaGanDay(h, 'b');
    expect(await tuKhoaGanDay(h, 'a'), ['a', 'b']);
    await Hive.close();
    d.deleteSync(recursive: true);
  });
}
