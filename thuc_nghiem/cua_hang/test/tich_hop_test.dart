// Mức tích hợp: toàn ứng dụng, chỉ giả ở mức HTTP. Chạy trên máy tính, không cần thiết bị.
import 'package:cua_hang/ung_dung.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'ho_tro.dart';

void main() {
  testWidgets('mở ứng dụng, thêm vào giỏ, đặt hàng, về danh sách', (t) async {
    final may = MayChuGia();
    await t.pumpWidget(UngDung(dio: taoDio(may), cucBo: await taoCucBo()));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Thêm Bút'));
    await t.tap(find.byTooltip('Giỏ hàng'));
    await t.pumpAndSettle();
    expect(find.text('Tổng: 130000 đ'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Hà Nội');
    await t.tap(find.text('Đặt hàng'));
    await t.pumpAndSettle();
    expect(find.text('Đã đặt đơn số 9'), findsOneWidget);
    await t.tap(find.text('Về danh sách'));
    await t.pumpAndSettle();
    expect(find.text('Bút'), findsOneWidget);
    expect(may.yeuCau, ['GET /san-pham', 'POST /don-hang']);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('mất mạng rồi thử lại thành công', (t) async {
    final may = MayChuGia()..matMang = true;
    await t.pumpWidget(UngDung(dio: taoDio(may), cucBo: await taoCucBo()));
    await t.pumpAndSettle();
    expect(find.text('Không có kết nối mạng'), findsOneWidget);
    may.matMang = false;
    await t.tap(find.text('Thử lại'));
    await t.pumpAndSettle();
    expect(find.text('Bút'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
