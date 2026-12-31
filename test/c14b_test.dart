import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sach/c11.dart';
import 'package:sach/c12.dart';
import 'package:sach/c14b.dart';

import 'c14_test.dart' show but;

class SanPhamRepoMock extends Mock implements SanPhamRepository {}

void kiemThuMock() {
  test('mở màn hình chỉ làm mới một lần', () async {
    final repo = SanPhamRepoMock();
    when(repo.theoDoi).thenAnswer((_) => Stream.value([but]));
    when(repo.lamMoi).thenAnswer((_) async => const ThanhCong(null));

    final cubit = SanPhamCubit(repo);
    await pumpEventQueue();

    expect(cubit.state.ds, [but]);
    verify(repo.lamMoi).called(1);
    await cubit.close();
  });
}

void kiemThuThoiGian() {
  test('chỉ tìm sau khi ngừng gõ 300 ms', () {
    fakeAsync((dongHo) {
      final daTim = <String>[];
      final o = TimKiemTre(daTim.add);

      o.go('b');
      dongHo.elapse(const Duration(milliseconds: 299));
      o.go('bút');
      dongHo.elapse(const Duration(milliseconds: 299));
      expect(daTim, isEmpty);

      dongHo.elapse(const Duration(milliseconds: 1));
      expect(daTim, ['bút']);
    });
  });
}

void kiemThuAnhMau() {
  testWidgets('thẻ sản phẩm khớp ảnh mẫu', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(
      home: Material(child: ListTile(title: Text('Bút'))),
    ));
    await expectLater(
      find.byType(ListTile),
      matchesGoldenFile('anh_mau/the_san_pham.png'),
    );
  });
}

void kiemThuTiepCan() {
  testWidgets('màn hình đạt quy tắc tiếp cận', (tester) async {
    final nguNghia = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: IconButton(
          tooltip: 'Thêm vào giỏ',
          icon: const Icon(Icons.add_shopping_cart),
          onPressed: () {},
        ),
      ),
    ));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    nguNghia.dispose();
  });
}

void kiemThuDoPhu() {
  test('phí giao', () {
    expect(phiGiao(600000), 0);
    expect(phiGiao(100000), 30000);
  });
}

void main() {
  kiemThuMock();
  kiemThuThoiGian();
  kiemThuAnhMau();
  kiemThuTiepCan();
  kiemThuDoPhu();
  test('lỗi biên không bị 14.phukiem phát hiện', () => expect(phiGiao(500000), isNot(0)));
  testWidgets('bỏ tooltip thì quy tắc nhãn thất bại', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(MaterialApp(home: Scaffold(body: IconButton(icon: const Icon(Icons.add), onPressed: () {}))));
    expect((await labeledTapTargetGuideline.evaluate(t)).passed, false);
    h.dispose();
  });
}

