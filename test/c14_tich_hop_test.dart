import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sach/c11.dart';
import 'package:sach/c14_trang.dart';

import 'c14_test.dart' show SanPhamRepoGia;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tải lỗi rồi thử lại thành công', (tester) async {
    final repo = SanPhamRepoGia()..ketQua = const ThatBai(MatKetNoi());
    await tester.pumpWidget(MaterialApp(home: SanPhamPage(repo: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Mất kết nối'), findsOneWidget);

    repo.ketQua = const ThanhCong(null);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Mất kết nối'), findsNothing);
  });
}
