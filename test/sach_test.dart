import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sach/c01.dart';
import 'package:sach/c02.dart' as c02;
import 'package:sach/c03.dart' as c03;
import 'package:sach/c04.dart';
import 'package:sach/c05.dart' as c05;
import 'package:sach/c05_thu_tu.dart' as thu_tu;
import 'package:sach/c06.dart' as c06;
import 'package:sach/c06_v2.dart' as v2;
import 'package:sach/c07.dart' as c07;
import 'package:sach/c08.dart' as c08;
import 'package:sach/c09.dart' as c09;
import 'package:sach/c10.dart' as c10;
import 'package:sach/c11.dart' as c11;
import 'package:sach/c12.dart' as c12;
import 'package:sach/c13.dart' as c13;
import 'package:sach/c13_inj.dart' as inj;
import 'package:sach/c15.dart' as c15;
import 'package:sqlite3/sqlite3.dart' show sqlite3;

class PhienGia implements KhoPhien {
  PhienGia(this.token, {this.lamMoiDuoc = true});
  String? token;
  bool lamMoiDuoc;
  int soLan = 0;
  @override
  Future<String?> get accessToken async => token;
  @override
  Future<bool> lamMoi() async {
    soLan++;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (lamMoiDuoc) token = 'moi';
    return lamMoiDuoc;
  }
}

class RepoDon extends c08.DonHangRepository {
  RepoDon() : super(Dio());
  List<DonHang> ds = const [DonHang(id: 1, trangThai: TrangThai.moi), DonHang(id: 2, trangThai: TrangThai.huy)];
  Object? loi;
  int goi = 0;
  @override
  Future<List<DonHang>> danhSach() async {
    goi++;
    if (loi != null) throw loi!;
    return ds;
  }
  @override
  Future<void> huy(int id) async => ds = [for (final d in ds) if (d.id != id) d];
}

class RepoTim implements c09.SanPhamRepository {
  final goi = <String>[];
  @override
  Future<List<SanPham>> danhSach() => throw c09.LoiMang('mang');
  @override
  Future<List<SanPham>> tim(String s) async {
    goi.add(s);
    return [];
  }
}

class RepoChiTiet implements c10.SanPhamRepository {
  @override
  Future<KetQua<SanPham>> chiTiet(int id) async => const ThatBai('hong');
}

class ApiTim implements c05.SanPhamApi {
  @override
  Future<List<SanPham>> tim(String s) async {
    await Future<void>.delayed(Duration(milliseconds: s == 'a' ? 600 : 10));
    return [SanPham(id: 1, ten: s, gia: 1)];
  }
}

class RepoDat implements c11.DonHangRepository {
  @override
  Future<c11.KetQua<c11.DonHangEntity>> tao(c11.GioHangEntity g, c11.DiaChi d) async =>
      const c11.ThanhCong(c11.DonHangEntity(9));
}

void main() {
  test('1 mẫu', () {
    expect(moTa(const ThanhCong([])), 'Không có sản phẩm');
    expect(moTa(const ThanhCong([SanPham(id: 1, ten: 'a', gia: 1)])), '1 sản phẩm');
    expect(moTa(const ThatBai('x')), 'Lỗi: x');
    expect(nhoLonNhat([3, 1, 2]), (1, 3));
  });

  testWidgets('2 nút yêu thích', (t) async {
    final nhan = <bool>[];
    await t.pumpWidget(MaterialApp(home: Material(child: c02.NutYeuThich(onDoi: nhan.add))));
    await t.tap(find.byType(IconButton));
    await t.pump();
    expect(nhan, [true]);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('3 chuyển hướng', (t) async {
    await t.pumpWidget(MaterialApp.router(routerConfig: c03.router));
    await t.pumpAndSettle();
    expect(find.text('dang-nhap'), findsOneWidget);
    c03.router.go('/san-pham/7');
    await t.pumpAndSettle();
    expect(find.text('dang-nhap'), findsOneWidget);
    c03.phien.dat(true);
    await t.pumpAndSettle();
    expect(find.text('chi-tiet 7'), findsOneWidget);
    c03.phien.dat(false);
    await t.pumpAndSettle();
    expect(find.text('dang-nhap'), findsOneWidget);
    for (final xau in ['https://xau.example/x', '//xau.example/x', r'/\xau.example/x']) {
      c03.phien.daDangNhap = false;
      c03.router.go('/dang-nhap?tu=${Uri.encodeComponent(xau)}');
      await t.pumpAndSettle();
      c03.phien.dat(true);
      await t.pumpAndSettle();
      expect(find.text('danh-sach'), findsOneWidget, reason: xau);
    }
  });

  testWidgets('3 biểu mẫu bị đóng khi đang gửi', (t) async {
    final c = Completer<void>();
    await t.pumpWidget(MaterialApp(home: c03.BieuMau(dangKy: (_) => c.future)));
    await t.enterText(find.byType(TextFormField), 'a@b');
    await t.tap(find.byType(FilledButton));
    await t.pump();
    await t.pumpWidget(const SizedBox());
    c.complete();
    await t.pump();
    expect(t.takeException(), isNull);
  });

  test('4 http và freezed', () async {
    final kq = await laySanPham(MockClient((r) async =>
        http.Response.bytes(utf8.encode('[{"id":1,"ten":"Bút","gia":5}]'), 200)));
    expect(kq.single.ten, 'Bút');
    await expectLater(laySanPham(MockClient((r) async => http.Response('', 500))), throwsA(isA<HttpException>()));
    final d = DonHang.fromJson(jsonDecode('{"id":1,"trang_thai":"moi"}') as Map<String, dynamic>);
    expect(d, const DonHang(id: 1, trangThai: TrangThai.moi));
    expect(() => DonHang.fromJson({'id': 1}), throwsA(anything));
  });

  group('4 interceptor', () {
    late HttpServer s;
    late int so401, soYeuCau;
    final dauDe = <String?>[];
    setUp(() async {
      HttpOverrides.global = null;
      so401 = soYeuCau = 0;
      dauDe.clear();
      s = await HttpServer.bind('127.0.0.1', 0);
      s.listen((r) async {
        soYeuCau++;
        final a = r.headers.value('authorization');
        dauDe.add(a);
        if (a != 'Bearer moi') {
          so401++;
          r.response.statusCode = 401;
        }
        await r.response.close();
      });
    });
    tearDown(() => s.close(force: true));
    (Dio, PhienGia) tao(PhienGia p, {bool cungDio = false}) {
      final o = BaseOptions(baseUrl: 'http://127.0.0.1:${s.port}');
      final dio = Dio(o);
      dio.interceptors.add(XacThucInterceptor(cungDio ? dio : Dio(o), p));
      return (dio, p);
    }

    test('năm yêu cầu chỉ cấp lại một lần', () async {
      final (dio, p) = tao(PhienGia('cu'));
      final r = await Future.wait([for (var i = 0; i < 5; i++) dio.get<dynamic>('/$i')]);
      expect(r.map((e) => e.statusCode), everyElement(200));
      expect(p.soLan, 1);
      expect((so401, soYeuCau), (5, 10));
    });
    test('cấp lại thất bại', () async {
      final (dio, _) = tao(PhienGia('cu', lamMoiDuoc: false));
      await expectLater(dio.get<dynamic>('/'), throwsA(isA<DioException>()));
    });
    test('không có token thì không gửi Bearer null', () async {
      final (dio, _) = tao(PhienGia(null, lamMoiDuoc: false));
      await expectLater(dio.get<dynamic>('/'), throwsA(isA<DioException>()));
      expect(dauDe, [null]);
    });
    test('gửi lại bằng cùng Dio thì treo nếu vẫn 401', () async {
      final p = PhienGia('cu')..lamMoiDuoc = true;
      final (dio, _) = tao(_PhienVanSai(p), cungDio: true);
      await expectLater(dio.get<dynamic>('/').timeout(const Duration(seconds: 1)), throwsA(isA<TimeoutException>()));
    });
  });

  test('5 thứ tự in', () async {
    final ra = <String>[];
    await runZoned(() async {
      thu_tu.main();
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }, zoneSpecification: ZoneSpecification(print: (_, _, _, l) => ra.add(l)));
    expect(ra, ['1', '2', '3', '4']);
  });

  test('5 tìm kiếm bỏ kết quả cũ, isolate, wait', () async {
    final tk = c05.TimKiem(ApiTim());
    final ra = <String>[];
    tk.ketQua.listen((d) => ra.add(d.single.ten));
    tk.go('a');
    await Future<void>.delayed(const Duration(milliseconds: 350));
    tk.go('b');
    await Future<void>.delayed(const Duration(milliseconds: 900));
    expect(ra, ['b']);
    await tk.dong();
    expect((await c05.trongIsolate('[{"id":1,"ten":"x","gia":2}]')).single.gia, 2);
    expect((await c05.taiTrangChu()).nguoiDung, 'An');
    await expectLater((Future<int>.error('e'), Future.value(1)).wait, throwsA(isA<ParallelWaitError<dynamic, dynamic>>()));
  });

  test('6 drift: theo dõi, ràng buộc, nâng lược đồ', () async {
    final tho = sqlite3.openInMemory();
    final db = c06.CoSoDuLieu(NativeDatabase.opened(tho, closeUnderlyingOnClose: false));
    final nhan = <int>[];
    final dk = db.theoDoi('út').listen((d) => nhan.add(d.length));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    c06.SanPhamsCompanion sp(int id, int gia) => c06.SanPhamsCompanion.insert(
        id: Value(id), ten: 'Bút $id', gia: gia, capNhatLuc: DateTime(2026));
    await db.luuTatCa([sp(1, 5), sp(2, 6)]);
    await db.luuTatCa([sp(1, 9)]);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(nhan.first, 0);
    expect(nhan.last, 2);
    await expectLater(db.luuTatCa([sp(3, -1)]), throwsA(anything));
    await dk.cancel();
    await db.close();
    final db2 = v2.CoSoDuLieu2(NativeDatabase.opened(tho));
    final d = await db2.select(db2.sanPhams).get();
    expect(d.length, 2);
    expect(d.first.yeuThich, false);
    expect((await db2.customSelect('PRAGMA foreign_keys').getSingle()).data.values.single, 1);
    await db2.close();
  });

  testWidgets('7 Provider', (t) async {
    await t.pumpWidget(c07.goc(const SanPham(id: 1, ten: 'a', gia: 1)));
    await t.tap(find.byType(FloatingActionButton));
    await t.pump();
    expect(find.text('so 1'), findsOneWidget);
    final g = c07.GioHang()..them(1);
    expect(() => g.dong[1] = 3, throwsUnsupportedError);
    g.dispose();
    expect(() => g.them(1), throwsFlutterError);
  });

  test('8 Riverpod', () async {
    final repo = RepoDon();
    final c = ProviderContainer.test(overrides: [c08.donHangRepoProvider.overrideWithValue(repo)]);
    c.listen(c08.donLocProvider, (_, _) {});
    expect(c.read(c08.danhSachDonProvider).isLoading, true);
    await c.read(c08.danhSachDonProvider.future);
    c.read(c08.boLocProvider.notifier).dat(TrangThai.huy);
    expect(c.read(c08.donLocProvider).single.id, 2);
    await c.read(c08.danhSachDonProvider.notifier).huy(2);
    expect(c.read(c08.danhSachDonProvider).value!.length, 1);
  });

  test('8 tự thử lại', () async {
    final repo = RepoDon()..loi = Exception('404');
    final c = ProviderContainer.test(overrides: [c08.donHangRepoProvider.overrideWithValue(repo)]);
    c.listen(c08.danhSachDonProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    expect(repo.goi, greaterThanOrEqualTo(3));
  });

  testWidgets('8 giao diện: lỗi rồi có dữ liệu, giữ dữ liệu khi làm mới lỗi', (t) async {
    final repo = RepoDon()..loi = Exception('x');
    late WidgetRef r;
    await t.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [c08.donHangRepoProvider.overrideWithValue(repo)],
      child: MaterialApp(home: Scaffold(body: Consumer(builder: (_, ref, _) {
        r = ref;
        return const c08.DanhSachDonPage();
      }))),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.pump();
    await t.pump();
    expect(find.text('Thử lại'), findsOneWidget);
    repo.loi = null;
    await t.tap(find.text('Thử lại'));
    await t.pump();
    await t.pump();
    expect(find.text('don 1'), findsOneWidget);
    repo.loi = Exception('y');
    r.invalidate(c08.danhSachDonProvider);
    await t.pump();
    await t.pump();
    expect(find.text('don 1'), findsOneWidget);
  });

  test('9 Cubit và restartable', () async {
    final repo = RepoTim();
    final cu = c09.SanPhamCubit(repo);
    await cu.tai();
    expect(cu.state, isA<c09.SanPhamLoi>());
    final b = c09.TimKiemBloc(repo);
    for (final s in ['a', 'ab', 'abc']) {
      b.add(c09.TuKhoaDoi(s));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(repo.goi, ['abc']);
    expect(b.state, isA<c09.TimKiemXong>());
  });

  test('10 ViewModel', () async {
    final vm = c10.ChiTietViewModel(RepoChiTiet(), 1);
    await vm.tai();
    expect((vm.loi, vm.dangTai), ('hong', false));
    final f = vm.tai();
    vm.dispose();
    await f;
  });

  test('11 Domain', () async {
    const gio = c11.GioHangEntity([c11.DongGio(100000, 2)]);
    expect((gio.phiGiao, gio.tong), (30000, 230000));
    expect(const c11.GioHangEntity([]).tong, 0);
    expect(const c11.GioHangEntity([c11.DongGio(300000, 1)]).phiGiao, 0);
    final datHang = c11.DatHang(RepoDat());
    const hn = c11.DiaChi('HN', trongVungGiao: true);
    expect(await datHang(gio, hn), isA<c11.ThanhCong<c11.DonHangEntity>>());
    final tb = await datHang(const c11.GioHangEntity([]), hn);
    expect((tb as c11.ThatBai).loi, isA<c11.GioTrong>());
  });

  test('12 đổi lỗi', () async {
    for (final (loai, ma, mong) in [
      (DioExceptionType.connectionError, null, isA<c11.MatKetNoi>()),
      (DioExceptionType.sendTimeout, null, isA<c11.MatKetNoi>()),
      (DioExceptionType.badResponse, 401, isA<c11.HetPhien>()),
      (DioExceptionType.badResponse, 500, isA<c11.LoiMayChu>()),
    ]) {
      final dio = Dio()
        ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) => h.reject(DioException(
            requestOptions: o, type: loai, response: ma == null ? null : Response(requestOptions: o, statusCode: ma)))));
      final kq = await c12.SanPhamRepositoryImpl(c12.SanPhamRemote(dio), c12.SanPhamLocal(c06.CoSoDuLieu(NativeDatabase.memory()))).lamMoi();
      expect((kq as c11.ThatBai).loi, mong, reason: '$loai');
    }
  });

  test('13 GetIt', () async {
    c13.dangKyPhuThuoc(const c13.CauHinh('http://127.0.0.1:1'));
    final a = c13.getIt<c12.SanPhamCubit>(), b = c13.getIt<c12.SanPhamCubit>();
    expect(identical(a, b), false);
    expect(identical(c13.getIt<c12.SanPhamRepository>(), c13.getIt<c12.SanPhamRepository>()), true);
    await a.close();
    await b.close();
    await c13.getIt.reset();
    inj.cauHinhPhuThuoc('dev');
    expect(inj.getIt<inj.SanPhamRepository>(), isA<inj.SanPhamRepositoryImpl>());
  });

  testWidgets('15 AnimatedBuilder dựng con một lần', (t) async {
    await t.pumpWidget(const MaterialApp(home: c15.HieuUng()));
    await t.pumpAndSettle();
    expect(c15.lanDungCon, 1);
  });
}

class _PhienVanSai extends PhienGia {
  _PhienVanSai(PhienGia p) : super(p.token);
  @override
  Future<bool> lamMoi() async {
    token = 'van-sai';
    return true;
  }
}
