// Chương 11: mười quy tắc của mien/test/mien_test.dart, kiểm qua màn hình.
import 'package:cua_hang/trinh_bay/cubit.dart';
import 'package:cua_hang/trinh_bay/trang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mien/mien.dart';

import 'ho_tro.dart' show DonHangRepoGia;

const but = SanPham(id: 1, ten: 'Bút', gia: 100000, tonKho: 3);
const vo = SanPham(id: 2, ten: 'Vở', gia: 99999, tonKho: 5);

void main() {
  late DonHangRepoGia repo;
  Future<void> mo(WidgetTester t, List<SanPham> gio) async {
    repo = DonHangRepoGia();
    final c = GioCubit(DatHang(repo));
    addTearDown(c.close);
    gio.forEach(c.them);
    await t.pumpWidget(BlocProvider.value(
      value: c,
      child: MaterialApp.router(routerConfig: taoRouter()..go('/gio')),
    ));
    await t.pumpAndSettle();
  }

  Future<void> dat(WidgetTester t, String tinh) async {
    await t.enterText(find.byType(TextField), tinh);
    await t.tap(find.text('Đặt hàng'));
    await t.pumpAndSettle();
  }

  testWidgets('giỏ trống không tính phí giao', (t) async {
    await mo(t, []);
    expect(find.text('Tổng: 0 đ'), findsOneWidget);
  });
  testWidgets('dưới ngưỡng thì cộng phí giao', (t) async {
    await mo(t, [vo]);
    expect(find.text('Tổng: 129999 đ'), findsOneWidget);
  });
  testWidgets('đúng ngưỡng thì miễn phí giao', (t) async {
    await mo(t, [but, but, but]);
    expect(find.text('Tổng: 300000 đ'), findsOneWidget);
  });
  testWidgets('sát dưới ngưỡng vẫn tính phí giao', (t) async {
    await mo(t, [vo, vo, vo]);
    expect(find.text('Phí giao: 30000 đ'), findsOneWidget);
  });
  testWidgets('thêm trùng sản phẩm thì tăng số lượng', (t) async {
    await mo(t, [but]);
    await t.tap(find.byTooltip('Thêm Bút'));
    await t.pump();
    expect(find.text('Bút x 2'), findsOneWidget);
  });
  testWidgets('không thêm quá tồn kho', (t) async {
    await mo(t, [but, but, but]);
    await t.tap(find.byTooltip('Thêm Bút'));
    await t.pump();
    expect(find.text('Bút không còn đủ hàng'), findsOneWidget);
  });
  testWidgets('bớt dòng còn một thì xóa dòng', (t) async {
    await mo(t, [but]);
    await t.tap(find.byTooltip('Bớt Bút'));
    await t.pump();
    expect(find.text('Bút x 1'), findsNothing);
  });
  testWidgets('đặt giỏ trống bị từ chối và không gọi repository', (t) async {
    await mo(t, []);
    await dat(t, 'Hà Nội');
    expect(find.text('Giỏ hàng chưa có sản phẩm'), findsOneWidget);
    expect(repo.soLan, 0);
  });
  testWidgets('ngoài vùng giao bị từ chối và không gọi repository', (t) async {
    await mo(t, [but]);
    await dat(t, 'Cà Mau');
    expect(find.text('Chưa giao hàng đến Cà Mau'), findsOneWidget);
    expect(repo.soLan, 0);
  });
  testWidgets('đặt hàng hợp lệ trả về đơn', (t) async {
    await mo(t, [but]);
    await dat(t, ' Hà Nội ');
    expect(find.text('Đã đặt đơn số 9'), findsOneWidget);
  });
}
