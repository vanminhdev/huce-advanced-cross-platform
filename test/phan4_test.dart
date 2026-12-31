import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sach/c01.dart' as c1;
import 'package:sach/c06.dart' show CoSoDuLieu;
import 'package:sach/c10b.dart';
import 'package:sach/c11.dart';
import 'package:sach/c12.dart' show SanPhamCubit, SanPhamRepository, SanPhamEntity;
import 'package:sach/c12b.dart';
import 'package:sach/c13.dart' show CauHinh;
import 'package:sach/c13_inj.dart' as inj;
import 'package:sach/c13b.dart';

class _DonRepo implements DonRepository {
  c1.KetQua<void> kq = const c1.ThanhCong(null);
  int goi = 0;
  @override
  Future<bool> daHuy(int id) async => false;
  @override
  Future<c1.KetQua<void>> huy(int id) async {
    goi++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return kq;
  }
}
class _View implements HuyDonView {
  final l = <String>[];
  @override
  void hienDaHuy() => l.add('huy');
  @override
  void hienDangXuLy(bool d) => l.add('$d');
  @override
  void hienLoi(String t) => l.add(t);
}
class KhoDonGia implements KhoDon {
  KhoDonGia(this.hienTai);
  DonHang hienTai;
  @override
  Future<DonHang> tim(int id) async => hienTai;
  @override
  Future<void> luu(DonHang d) async => hienTai = d;
}
class KhoDiemGia implements KhoDiem {
  final daHoan = <int>[];
  @override
  Future<void> hoanDiem(int id) async => daHoan.add(id);
}
class RepoRong implements SanPhamRepository {
  KetQua<void> kq = const ThanhCong(null);
  final c = StreamController<List<SanPhamEntity>>.broadcast();
  @override
  Stream<List<SanPhamEntity>> theoDoi() => c.stream;
  @override
  Future<KetQua<void>> lamMoi() async => kq;
}

void kiemThuHuyDon() {
  final taoLuc = DateTime(2026, 12, 1, 8);
  late KhoDonGia don;
  late KhoDiemGia diem;
  HuyDon ca(DateTime luc) => HuyDon(don, diem, () => luc);

  setUp(() {
    don = KhoDonGia(DonHang(id: 1, taoLuc: taoLuc));
    diem = KhoDiemGia();
  });

  test('hủy trong hạn thì lưu đơn và hoàn điểm', () async {
    final kq = await ca(taoLuc.add(const Duration(hours: 24)))(1);
    expect(kq, isA<ThanhCong<DonHang>>());
    expect(don.hienTai.trangThai, TrangThaiDon.daHuy);
    expect(diem.daHoan, [1]);
  });

  test('quá hạn một giây thì từ chối và không đổi gì', () async {
    final luc = taoLuc.add(const Duration(hours: 24, seconds: 1));
    final kq = await ca(luc)(1);
    expect((kq as ThatBai).loi, isA<QuaHanHuy>());
    expect(don.hienTai.trangThai, TrangThaiDon.moi);
    expect(diem.daHoan, isEmpty);
  });
}

void kiemThuVoiGetIt() {
  final g = GetIt.asNewInstance();

  setUp(() => g.registerSingleton<SanPhamRepository>(RepoRong()));
  tearDown(g.reset);

  test('Cubit dùng repository đã đăng ký', () async {
    final c = SanPhamCubit(g());
    await Future<void>.delayed(Duration.zero);
    expect(c.state.ds, isEmpty);
    expect(c.state.dangTai, false);
    await c.close();
  });
}

void main() {
  test('10 MVP', () async {
    final v = _View();
    await HuyDonPresenter(v, (_) async => const c1.ThatBai('hong')).khiBamHuy(1);
    await HuyDonPresenter(v, (_) async => const c1.ThanhCong(null)).khiBamHuy(1);
    expect(v.l, ['true', 'false', 'hong', 'true', 'false', 'huy']);
  });
  testWidgets('10 MVVM', (t) async {
    final r = _DonRepo()..kq = const c1.ThatBai('Mất mạng');
    final tao = DateTime(2026);
    var gio = tao;
    final vm = HuyDonViewModel(r, Don(1, tao), gio: () => gio);
    await t.pumpWidget(MaterialApp(home: Material(child: NutHuyDonMoi(vm: vm))));
    unawaited(vm.huy.chay());
    unawaited(vm.huy.chay());
    await t.pump(const Duration(milliseconds: 10));
    expect(r.goi, 1);
    expect(find.text('Mất mạng'), findsOneWidget);
    r.kq = const c1.ThanhCong(null);
    await t.tap(find.text('Hủy đơn'));
    await t.pump(const Duration(milliseconds: 10));
    expect(find.text('Đã hủy'), findsOneWidget);
    final vm2 = HuyDonViewModel(r, Don(1, tao), gio: () => gio);
    gio = tao.add(const Duration(hours: 24));
    expect(vm2.huyDuoc, false);
    final f = vm2.huy.chay();
    vm2.dispose();
    await t.pump(const Duration(milliseconds: 10));
    await f;
  });
  test('10 Riverpod', () async {
    final c = ProviderContainer.test(overrides: [donRepoProvider.overrideWithValue(_DonRepo())]);
    c.listen(huyDonProvider(1), (_, _) {});
    expect(await c.read(huyDonProvider(1).future), false);
    await c.read(huyDonProvider(1).notifier).huy();
    expect(c.read(huyDonProvider(1)).value, true);
  });

  kiemThuHuyDon();
  test('11 giá trị, chuyển trạng thái', () {
    expect(Email.tao(' A@b.VN ')!.giaTri, 'a@b.vn');
    expect(Email.tao('x'), isNull);
    expect(() => KhoangGia(5, 1), throwsArgumentError);
    expect(KhoangGia(1, 5).chua(5), true);
    final d = DonHang(id: 1, taoLuc: DateTime(2026), trangThai: TrangThaiDon.dangGiao);
    final kq = d.chuyen(TrangThaiDon.daHuy);
    expect(thongBao((kq as ThatBai).loi), 'Đơn không còn ở trạng thái cho phép');
  });

  test('12 repo theo hạn, giao dịch không lộ danh sách rỗng', () async {
    var goi = 0;
    var mat = false;
    final dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
        goi++;
        if (mat) return h.reject(DioException(requestOptions: o, type: DioExceptionType.connectionError));
        h.resolve(Response(requestOptions: o, data: jsonDecode('[{"id":$goi,"ten":"Bút","gia":5}]')));
      }));
    final db = CoSoDuLieu(NativeDatabase.memory());
    var gio = DateTime(2026);
    final r = SanPhamRepo(SanPhamXa(dio), SanPhamCucBo(db), gio: () => gio);
    final nhan = <int>[];
    await r.lamMoiNeuCu();
    final dk = r.theoDoi().listen((d) => nhan.add(d.length));
    await Future.wait([r.lamMoi(), r.lamMoi()]);
    expect(goi, 2);
    await r.lamMoiNeuCu();
    expect(goi, 2);
    gio = gio.add(const Duration(minutes: 11));
    mat = true;
    expect(await r.lamMoiNeuCu(), isA<ThatBai<void>>());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(nhan, everyElement(1));
    await dk.cancel();
    await db.close();
  });
  testWidgets('12 trang', (t) async {
    final r = RepoRong();
    await t.pumpWidget(MaterialApp(home: Scaffold(body: BlocProvider(create: (_) => SanPhamCubit(r), child: const DanhSachSanPham()))));
    await t.pump();
    await t.pump();
    expect(find.text('Chưa có sản phẩm'), findsOneWidget);
    r.c.add(const [SanPhamEntity(id: 1, ten: 'Bút', gia: 5, conHang: true)]);
    r.kq = const ThatBai(MatKetNoi());
    await t.pump();
    await t.pump();
    await t.fling(find.text('Bút'), const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(find.text('Bút'), findsOneWidget);
    expect(find.text('Đang hiển thị dữ liệu đã lưu'), findsOneWidget);
  });

  kiemThuVoiGetIt();
  test('13 thủ công, phạm vi, bất đồng bộ, môi trường', () async {
    final l = LapRap(const CauHinh('http://127.0.0.1:1'));
    expect(identical(l.sanPham, l.sanPham), true);
    await l.dong();
    final g = GetIt.asNewInstance();
    await batDauPhien(g, 'a');
    final a = g<GioCuaToi>();
    await ketThucPhien(g);
    expect((a.daDong, g.isRegistered<GioCuaToi>()), (true, false));
    await batDauPhien(g, 'b');
    expect(g<GioCuaToi>().chu, 'b');
    await khoiDong(g);
    expect(g<DichVuGia>().c, isA<CauHinhXa>());
    for (final (m, ten) in [('dev', 'giả'), ('prod', 'thật')]) {
      await inj.getIt.reset();
      inj.cauHinhPhuThuoc(m);
      expect(inj.getIt<inj.ThanhToanApi>().ten, ten);
    }
  });
}
