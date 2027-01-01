// Mức widget: từng màn hình với repository giả.
import 'dart:async';

import 'package:cua_hang/trinh_bay/cubit.dart';
import 'package:cua_hang/trinh_bay/trang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mien/mien.dart';

import 'ho_tro.dart';

Future<void> mo(WidgetTester t, Widget trang,
    {SanPhamRepoGia? sanPham, DonHangRepoGia? don, List<SanPham> gio = const []}) async {
  await t.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SanPhamCubit(sanPham ?? SanPhamRepoGia())),
      BlocProvider(create: (_) {
        final c = GioCubit(DatHang(don ?? DonHangRepoGia()));
        gio.forEach(c.them);
        return c;
      }),
    ],
    child: MaterialApp(home: trang),
  ));
  await t.pump();
}

void main() {
  testWidgets('danh sách hiện sản phẩm và khóa nút khi hết hàng', (t) async {
    await mo(t, const DanhSachPage());
    expect(find.text('100000 đ'), findsOneWidget);
    expect(find.text('Hết hàng'), findsOneWidget);
    final nut = t.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add).last);
    expect(nut.onPressed, isNull);
  });
  testWidgets('tải lỗi thì hiện thông báo và thử lại được', (t) async {
    final repo = SanPhamRepoGia()..ketQua = const ThatBai(MatKetNoi());
    await mo(t, const DanhSachPage(), sanPham: repo);
    expect(find.text('Không có kết nối mạng'), findsOneWidget);
    repo.ketQua = const ThanhCong(null);
    await t.tap(find.text('Thử lại'));
    await t.pump();
    await t.pump();
    expect(find.text('Bút'), findsOneWidget);
  });
  testWidgets('giỏ hiện phí giao và tổng tiền', (t) async {
    await mo(t, const GioPage(), gio: [but, but]);
    expect(find.text('Phí giao: 30000 đ'), findsOneWidget);
    expect(find.text('Tổng: 230000 đ'), findsOneWidget);
  });
  testWidgets('thêm quá tồn kho thì báo hết hàng', (t) async {
    await mo(t, const GioPage(), gio: [but, but, but]);
    await t.tap(find.byTooltip('Thêm Bút'));
    await t.pump();
    expect(find.text('Bút không còn đủ hàng'), findsOneWidget);
  });
  testWidgets('nhấn đặt hàng thì gửi một đơn và khóa nút khi đang gửi', (t) async {
    final don = DonHangRepoGia()
      ..cho = Completer<void>()
      ..ketQua = const ThatBai(LoiMayChu());
    await mo(t, const GioPage(), don: don, gio: [but]);
    await t.enterText(find.byType(TextField), 'Hà Nội');
    await t.tap(find.text('Đặt hàng'));
    await t.pump();
    expect(don.soLan, 1);
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    don.cho!.complete();
    await t.pump();
    await t.pump();
    expect(find.text('Máy chủ gặp sự cố, thử lại sau'), findsOneWidget);
  });
}
