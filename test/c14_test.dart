import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sach/c11.dart';
import 'package:sach/c12.dart';
import 'package:sach/c14_trang.dart';

class SanPhamRepoGia implements SanPhamRepository {
  KetQua<void> ketQua = const ThanhCong(null);
  final _ds = StreamController<List<SanPhamEntity>>.broadcast();

  void phat(List<SanPhamEntity> ds) => _ds.add(ds);

  @override
  Stream<List<SanPhamEntity>> theoDoi() => _ds.stream;
  @override
  Future<KetQua<void>> lamMoi() =>
      Future.delayed(const Duration(milliseconds: 100), () => ketQua);
}

const but = SanPhamEntity(id: 1, ten: 'Bút', gia: 5000, conHang: true);

void main() {
  late SanPhamRepoGia repo;
  setUp(() => repo = SanPhamRepoGia());

  blocTest<SanPhamCubit, SanPhamState>(
    'giữ dữ liệu và báo lỗi khi mất mạng',
    build: () => SanPhamCubit(repo),
    act: (c) async {
      repo.phat([but]);
      repo.ketQua = const ThatBai(MatKetNoi());
      await c.lamMoi();
    },
    verify: (c) {
      expect(c.state.ds, [but]);
      expect(c.state.loi, isA<MatKetNoi>());
    },
  );
}

void kiemThuWidget() {
testWidgets('hiện nút thử lại khi tải lỗi', (tester) async {
  await tester.pumpWidget(MaterialApp(
    home: SanPhamPage(repo: SanPhamRepoGia()
      ..ketQua = const ThatBai(MatKetNoi())),
  ));
  await tester.pumpAndSettle();

  expect(find.text('Mất kết nối'), findsOneWidget);
  await tester.tap(find.widgetWithText(FilledButton, 'Thử lại'));
  await tester.pump();
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  await tester.pumpAndSettle();
});
}
