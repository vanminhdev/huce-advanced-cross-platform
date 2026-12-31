import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart' as p;
import 'package:sach/c04.dart' show DonHang, TrangThai;
import 'package:sach/c07.dart' show GioHang;
import 'package:sach/c07b.dart';
import 'package:sach/c08.dart' show danhSachDonProvider, donHangRepoProvider, DonHangRepository;
import 'package:sach/c08b.dart';
import 'package:sach/c09b.dart';
import 'package:dio/dio.dart' show Dio;

class _Api implements YeuThichApi {
  bool loi = false;
  @override
  Future<Set<int>> tai() async => {1};
  @override
  Future<void> luu(Set<int> ds) async {
    if (loi) throw 'x';
  }
}

class _Repo extends DonHangRepository {
  _Repo() : super(Dio());
  int goi = 0;
  bool loi = false;
  @override
  Future<List<DonHang>> danhSach() async => loi ? throw Exception('x') : [];
  @override
  Future<DonHang> chiTiet(int id) async {
    goi++;
    return DonHang(id: id, trangThai: TrangThai.moi);
  }
}

class _HaiSuKien extends Bloc<GioEvent, List<String>> {
  _HaiSuKien() : super(const []) {
    on<ThemMuc>((e, emit) async {
      emit([...state, 'them bat dau']);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      emit([...state, 'them xong']);
    }, transformer: sequential());
    on<XoaMuc>((e, emit) => emit([...state, 'xoa']), transformer: sequential());
  }
}

void main() {
  test('7 giỏ', kiemThuGio);
  testWidgets('7 Selector chỉ dựng nút đổi, InheritedWidget, đếm', (t) async {
    final dem = <int>[];
    await t.pumpWidget(MaterialApp(
      home: p.ChangeNotifierProvider(
        create: (_) => GioHang(),
        child: const Scaffold(body: Column(children: [NutGio(sanPhamId: 1), NutGio(sanPhamId: 2)])),
      ),
    ));
    await t.tap(find.text('Thêm').first);
    await t.pump();
    expect(find.text('Đã có 1'), findsOneWidget);
    expect(find.text('Thêm'), findsOneWidget);
    var dung = 0;
    final con = Builder(builder: (c) {
      dung++;
      return Text(PhamViNgonNgu.cua(c), textDirection: TextDirection.ltr);
    });
    for (final m in ['vi', 'vi', 'en']) {
      await t.pumpWidget(PhamViNgonNgu(ma: m, child: con));
    }
    expect((dung, find.text('en').evaluate().length), (2, 1));
    await t.pumpWidget(MaterialApp(home: Material(child: BoDem(so: 1, onDoi: dem.add))));
    await t.tap(find.byTooltip('Giảm'));
    expect(dem, [0]);
    await t.pumpWidget(const MaterialApp(home: Material(child: OMatKhau())));
    await t.tap(find.byTooltip('Hiện mật khẩu'));
    await t.pump();
    expect(t.widget<TextField>(find.byType(TextField)).obscureText, false);
  });
  testWidgets('7 đổi người dùng xóa giỏ và nơi nghe được dựng lại', (t) async {
    late BuildContext c;
    await t.pumpWidget(cungCap(child: Builder(builder: (x) {
      c = x;
      return Text('${x.watch0<GioTheoNguoiDung>().muc.length}', textDirection: TextDirection.ltr);
    })));
    c.read0<GioTheoNguoiDung>().them(1);
    await t.pump();
    expect(find.text('1'), findsOneWidget);
    c.read0<PhienDangNhap>().dat('b');
    await t.pump();
    expect(find.text('0'), findsOneWidget);
  });

  test('8 kiểm thử', kiemThuTonKho);
  test('8 bộ lọc, yêu thích', () async {
    final api = _Api();
    final c = ProviderContainer.test(overrides: [yeuThichApiProvider.overrideWithValue(api)]);
    c.read(boLocDonProvider.notifier)..datTuKhoa(' a ')..doiChuaGiao();
    expect((c.read(boLocDonProvider).tuKhoa, c.read(boLocDonProvider).chiChuaGiao), ('a', true));
    final n = c.read(yeuThichProvider.notifier);
    expect(await n.doi(2), true);
    expect(c.read(yeuThichProvider).value, {1, 2});
    api.loi = true;
    expect(await n.doi(1), false);
    expect(c.read(yeuThichProvider).value, {1, 2});
  });
  test('8 thử lại theo chính sách, lỗi nghiệp vụ dừng ngay', () async {
    expect([0, 1, 2, 3].map((l) => chinhSachThuLai(l, Exception())?.inMilliseconds), [200, 400, 800, null]);
    final k = KhoGia({});
    final c = ProviderContainer.test(overrides: [khoProvider.overrideWithValue(k)]);
    c.listen(khoProviderCoThuLai, (_, _) {}, onError: (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(k.goi, 1);
  });
  testWidgets('8 keepAlive 5 phút; listen báo lỗi', (t) async {
    final r = _Repo();
    final c = ProviderContainer(overrides: [donHangRepoProvider.overrideWithValue(r)], retry: (_, _) => null);
    Future<void> doc() async {
      final s = c.listen(chiTietLuuDemProvider(1), (_, _) {});
      await t.pump();
      s.close();
      await t.pump();
    }
    await doc();
    await doc();
    expect(r.goi, 1);
    await t.pump(const Duration(minutes: 6));
    await doc();
    expect(r.goi, 2);
    await t.pumpWidget(UncontrolledProviderScope(container: c, child: const MaterialApp(home: Scaffold(body: ThanhLoc()))));
    await t.pump();
    r.loi = true;
    c.invalidate(danhSachDonProvider);
    await t.pump();
    await t.pump();
    await t.pump();
    expect(find.text('Không cập nhật được'), findsOneWidget);
    await t.tap(find.byType(FilterChip));
    await t.pump();
    expect(t.widget<FilterChip>(find.byType(FilterChip)).selected, true);
    await t.pumpAndSettle();
    c.dispose();
    await t.pump(const Duration(minutes: 6));
  });

  kiemThuDangKy();
  test('9 xếp hàng chung và riêng, observer', () async {
    final nk = <String>[];
    Bloc.observer = NhatKyBloc(nk.add);
    final b = GioBloc((_) => Future.delayed(const Duration(milliseconds: 5)));
    b..add(ThemMuc(1))..add(ThemMuc(2))..add(XoaMuc(1));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(b.state, [2]);
    expect(nk, ['GioBloc: ThemMuc', 'GioBloc: ThemMuc', 'GioBloc: XoaMuc']);
    final h = _HaiSuKien()..add(ThemMuc(1))..add(XoaMuc(1));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(h.state, ['them bat dau', 'xoa', 'them xong']);
  });
  testWidgets('9 trang đăng ký', (t) async {
    await t.pumpWidget(MaterialApp(home: Scaffold(body: DangKyPage(gui: (_) async => false))));
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await t.enterText(find.byType(TextField), 'a@b');
    await t.pump();
    await t.tap(find.byType(FilledButton));
    await t.pump();
    await t.pump();
    expect(find.text('Không gửi được'), findsOneWidget);
  });
}

extension on BuildContext {
  T watch0<T>() => p.Provider.of<T>(this);
  T read0<T>() => p.Provider.of<T>(this, listen: false);
}
