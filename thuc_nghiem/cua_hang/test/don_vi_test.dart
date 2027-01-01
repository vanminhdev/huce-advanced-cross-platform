// Mức đơn vị: từng lớp, các lớp lân cận được giả.
import 'dart:convert';

import 'package:cua_hang/du_lieu/san_pham_model.dart';
import 'package:cua_hang/trinh_bay/cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mien/mien.dart';

import 'ho_tro.dart';

void main() {
  test('phí giao ở hai phía của ngưỡng', () {
    expect(const GioHang([DongGio(but, 2)]).tong, 230000);
    expect(const GioHang([DongGio(but, 3)]).tong, 300000);
  });
  test('không thêm quá tồn kho', () {
    expect(const GioHang([DongGio(but, 3)]).them(but), isA<ThatBai<GioHang>>());
  });
  test('đọc được mẫu phản hồi thật của máy chủ', () {
    final ds = jsonDecode(MayChuGia.jsonSanPham) as List;
    final sp = SanPhamModel.fromJson(ds.first as Map<String, dynamic>).toEntity();
    expect((sp.ten, sp.gia, sp.tonKho), ('Bút', 100000, 3));
  });
  test('tạo cubit thì tải danh sách', () async {
    final repo = SanPhamRepoGia();
    final c = SanPhamCubit(repo);
    await pumpEventQueue();
    expect(repo.soLanTai, 1);
    expect(c.state.ds, hasLength(2));
    await c.close();
  });
  test('tải lỗi thì giữ lỗi trong trạng thái', () async {
    final c = SanPhamCubit(SanPhamRepoGia()..ketQua = const ThatBai(MatKetNoi()));
    await pumpEventQueue();
    expect(c.state.loi, isA<MatKetNoi>());
    await c.close();
  });
  test('đặt hàng thành công thì xóa giỏ', () async {
    final c = GioCubit(DatHang(DonHangRepoGia()))..them(but);
    await c.dat('Hà Nội');
    expect(c.state.don?.id, 9);
    expect(c.state.gio.dong, isEmpty);
    await c.close();
  });
  test('đặt hàng thất bại thì giữ giỏ', () async {
    final repo = DonHangRepoGia()..ketQua = const ThatBai(LoiMayChu());
    final c = GioCubit(DatHang(repo))..them(but);
    await c.dat('Hà Nội');
    expect(c.state.gio.dong, hasLength(1));
    expect(c.state.loi, isA<LoiMayChu>());
    await c.close();
  });
}
