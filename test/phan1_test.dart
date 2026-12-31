import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sach/c01.dart';
import 'package:sach/c01b.dart' as a;
import 'package:sach/c01b.dart' show DinhDangTien;
import 'package:sach/c02b.dart';
import 'package:sach/c03b.dart';

void main() {
  test('1 hàm, mẫu, bộ nhớ', () {
    expect(a.tinhTien(1000, soLuong: 2, giam: 10), 1800);
    const ds = [SanPham(id: 1, ten: 'Bút', gia: 5), SanPham(id: 2, ten: 'X', gia: 0)];
    expect(a.nhanHang(ds, coKhuyenMai: true), ['Khuyến mại', 'Bút: 5 đ', 'Hết danh sách']);
    expect(a.tongGia(ds), 5);
    expect((a.HoSo()..bietDanh = 'abc').doDai, 3);
    expect(1250000.vnd, '1.250.000 đ');
    expect(999.vnd, '999 đ');
    expect(const a.MaSanPham(3).hopLe, true);
    expect(a.docDiaChi({'tinh': 'HN', 'xa': 'B'}), 'B, HN');
    expect(a.docDiaChi({'tinh': 'HN'}), 'HN');
    expect(a.docDiaChi(3), 'Chưa có địa chỉ');
    expect([9.0, 7.0, 6.0, 2.0, 11.0].map(a.xepLoai), ['Giỏi', 'Khá', 'Trung bình', 'Yếu', 'Không hợp lệ']);
    final (x, y, z) = a.saoChep();
    expect((x, y, z).toString(), '([1, 2, 3], [1, 2, 3], [1, 2])');
  });
  test('1 mixin', () {
    final k = a.KhoHang()..nhap('bút');
    expect((k.nhatKy, k.soLan).toString(), '([[kho] nhập bút], 1)');
  });

  testWidgets('2 didUpdateWidget tải lại khi đổi mã', (t) async {
    final goi = <int>[];
    Future<String> tai(int id) async {
      goi.add(id);
      return 'sp $id';
    }
    for (final id in [1, 1, 2]) {
      await t.pumpWidget(MaterialApp(home: AnhSanPham(id: id, tai: tai)));
      await t.pump();
    }
    expect(goi, [1, 2]);
    expect(find.text('sp 2'), findsOneWidget);
  });
  testWidgets('2 sliver chỉ dựng phần thấy, thích ứng, chủ đề', (t) async {
    await t.pumpWidget(ungDung(TrangChiTiet(ten: 'Bút', nhanXet: [for (var i = 0; i < 1000; i++) 'nx $i'])));
    expect(find.byType(ListTile).evaluate().length, lessThan(30));
    const w = SanPhamThichUng(danhSach: Text('ds'), chiTiet: Text('ct'));
    await t.pumpWidget(ungDung(w));
    expect(find.text('ct'), findsOneWidget);
    await t.pumpWidget(ungDung(const Center(child: SizedBox(width: 400, child: w))));
    expect(find.text('ct'), findsNothing);
    expect(taoChuDe(Brightness.dark).colorScheme.brightness, Brightness.dark);
  });
  testWidgets('2 Container ở gốc chiếm hết màn hình, Text dài trong Row gây tràn', (t) async {
    await t.pumpWidget(Container(width: 100, color: const Color(0xFF000000)));
    expect(t.getSize(find.byType(Container)).width, 800);
    await t.pumpWidget(Center(child: Container(width: 100, color: const Color(0xFF000000))));
    expect(t.getSize(find.byType(Container)).width, 100);
    await t.pumpWidget(MaterialApp(home: Row(children: [Text('a ' * 500)])));
    expect(t.takeException().toString(), contains('overflowed'));
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: Row(children: [TextField()]))));
    expect(t.takeException(), isNotNull);
  });

  testWidgets('3 vuốt xóa và hoàn tác', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: DanhSachVuot(banDau: ['a', 'b']))));
    await t.drag(find.text('a'), const Offset(600, 0));
    await t.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    await t.tap(find.text('Hoàn tác'));
    await t.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);
  });
  test('3 kiểm tra email', () {
    expect([null, 'a', 'a@b.vn'].map(kiemTraEmail), ['Nhập email', 'Email không đúng định dạng', null]);
  });
  testWidgets('3 PopScope và Navigator', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => Scaffold(body: Column(children: [
        TextButton(onPressed: () => chonMau(c), child: const Text('mau')),
        TextButton(
          onPressed: () => Navigator.push(c, MaterialPageRoute<void>(
            builder: (_) => const ChanThoat(coThayDoi: true, child: Scaffold(body: Text('bieu mau'))))),
          child: const Text('mo')),
        oEmail(TextEditingController()),
      ]))),
    ));
    await t.tap(find.text('mau'));
    await t.pumpAndSettle();
    await t.tap(find.text('Xanh'));
    await t.pumpAndSettle();
    expect(find.text('Đã chọn Xanh'), findsOneWidget);
    await t.tap(find.text('mo'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Ở lại'));
    await t.pumpAndSettle();
    expect(find.text('bieu mau'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Bỏ'));
    await t.pumpAndSettle();
    expect(find.text('bieu mau'), findsNothing);
  });
  testWidgets('3 thẻ giữ trạng thái', (t) async {
    await t.pumpWidget(MaterialApp.router(routerConfig: routerTheo3The));
    await t.pumpAndSettle();
    await t.tap(find.text('dem 0'));
    await t.pump();
    await t.tap(find.text('Đơn hàng'));
    await t.pumpAndSettle();
    expect(find.text('trang don'), findsOneWidget);
    await t.tap(find.text('Trang chủ'));
    await t.pumpAndSettle();
    expect(find.text('dem 1'), findsOneWidget);
    routerTheo3The.go('/xyz');
    await t.pumpAndSettle();
    expect(find.text('Không có trang /xyz'), findsOneWidget);
  });
}
