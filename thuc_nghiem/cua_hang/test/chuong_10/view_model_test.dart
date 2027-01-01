// Cùng bảy hành vi với hanh_vi.dart, kiểm ở ViewModel.
import 'package:cua_hang/man_hinh/don.dart';
import 'package:cua_hang/man_hinh/don_hang_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'du_lieu.dart';

void main() {
  late DonServiceGia s;
  late DonHangViewModel vm;
  setUp(() async {
    s = DonServiceGia();
    vm = DonHangViewModel(s, gio: () => bayGio);
    await vm.tai();
  });
  tearDown(() => vm.dispose());
  List<int> ma() => [for (final d in vm.hien) d.id];

  test('đơn mới nhất trước và đảo được thứ tự', () {
    expect(ma(), [1, 2, 3, 4]);
    vm.daoThuTu();
    expect(ma(), [4, 3, 2, 1]);
  });
  test('tìm theo tên khách và mã đơn', () {
    vm.tim('an');
    expect(ma(), [1, 4]);
    vm.tim('3');
    expect(ma(), [3]);
  });
  test('lọc theo trạng thái', () {
    vm.datLoc(TrangThai.daGiao);
    expect(ma(), [3]);
  });
  test('doanh thu và tỷ lệ hủy', () {
    expect((vm.doanhThu, vm.tyLeHuy), (500000, 25));
  });
  test('chỉ hủy được đơn mới trong 24 giờ', () async {
    expect([for (final d in vm.hien) if (vm.huyDuoc(d)) d.id], [1]);
    await vm.huy(vm.hien.first);
    expect((s.daHuy.single, vm.tyLeHuy), (1, 50));
  });
  test('hủy lỗi thì giữ đơn và báo lỗi', () async {
    s.loi = true;
    await vm.huy(vm.hien.first);
    expect(vm.loi, 'Không hủy được đơn 1');
    expect(vm.huyDuoc(vm.hien.first), isTrue);
  });
  test('tải lỗi thì thử lại được', () async {
    final m = DonHangViewModel(s..loi = true);
    await m.tai();
    expect(m.loi, 'Không tải được đơn hàng');
    s.loi = false;
    await m.tai();
    expect(m.hien, hasLength(4));
    m.dispose();
  });
}
