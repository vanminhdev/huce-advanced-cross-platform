// Bộ kiểm thử widget dùng chung cho bản trước và bản sau khi tái cấu trúc.
import 'package:cua_hang/man_hinh/don.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'du_lieu.dart';

typedef TaoTrang = Widget Function(DonService service, DateTime Function() gio);

void kiemThuHanhVi(TaoTrang tao) {
  Future<DonServiceGia> mo(WidgetTester t, {bool loi = false}) async {
    final s = DonServiceGia()..loi = loi;
    await t.pumpWidget(MaterialApp(home: tao(s, () => bayGio)));
    await t.pumpAndSettle();
    return s;
  }

  List<String> tieuDe(WidgetTester t) => [
        for (final w in t.widgetList<ListTile>(find.byType(ListTile)))
          (w.title! as Text).data!,
      ];

  testWidgets('hiện đơn mới nhất trước và đảo được thứ tự', (t) async {
    await mo(t);
    expect(tieuDe(t), ['1 - An', '2 - Bình', '3 - Chi', '4 - An']);
    await t.tap(find.text('Mới nhất trước'));
    await t.pump();
    expect(tieuDe(t).first, '4 - An');
  });
  testWidgets('tìm theo tên khách và mã đơn', (t) async {
    await mo(t);
    await t.enterText(find.byType(TextField), 'an');
    await t.pump();
    expect(tieuDe(t), ['1 - An', '4 - An']);
    await t.enterText(find.byType(TextField), '3');
    await t.pump();
    expect(tieuDe(t), ['3 - Chi']);
  });
  testWidgets('lọc theo trạng thái', (t) async {
    await mo(t);
    await t.tap(find.text('Tất cả'));
    await t.pumpAndSettle();
    await t.tap(find.text('Đã giao').last);
    await t.pumpAndSettle();
    expect(tieuDe(t), ['3 - Chi']);
  });
  testWidgets('hiện doanh thu và tỷ lệ hủy', (t) async {
    await mo(t);
    expect(find.text('Doanh thu: 500.000 đ'), findsOneWidget);
    expect(find.text('Tỷ lệ hủy: 25%'), findsOneWidget);
  });
  testWidgets('chỉ hủy được đơn mới trong 24 giờ', (t) async {
    final s = await mo(t);
    expect(find.text('Hủy'), findsOneWidget);
    await t.tap(find.text('Hủy'));
    await t.pumpAndSettle();
    await t.tap(find.text('Đồng ý'));
    await t.pumpAndSettle();
    expect(s.daHuy, [1]);
    expect(find.text('Tỷ lệ hủy: 50%'), findsOneWidget);
  });
  testWidgets('hủy lỗi thì giữ đơn và báo lỗi', (t) async {
    final s = await mo(t);
    s.loi = true;
    await t.tap(find.text('Hủy'));
    await t.pumpAndSettle();
    await t.tap(find.text('Đồng ý'));
    await t.pumpAndSettle();
    expect(find.text('Không hủy được đơn 1'), findsOneWidget);
    expect(find.text('Hủy'), findsOneWidget);
  });
  testWidgets('tải lỗi thì thử lại được', (t) async {
    final s = await mo(t, loi: true);
    expect(find.text('Không tải được đơn hàng'), findsOneWidget);
    s.loi = false;
    await t.tap(find.text('Thử lại'));
    await t.pumpAndSettle();
    expect(tieuDe(t), hasLength(4));
  });
}
