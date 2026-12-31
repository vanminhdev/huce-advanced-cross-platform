// Thực nghiệm Chương 8: thay phụ thuộc và hành vi thử lại, đồng hồ giả.
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sach/c04.dart';
import 'package:sach/c08.dart';

class KhoGia extends DonHangRepository {
  KhoGia() : super(Dio());
  var ds = const [DonHang(id: 1, trangThai: TrangThai.moi), DonHang(id: 2, trangThai: TrangThai.moi)];
  bool hong = false;
  int soGoi = 0;
  @override
  Future<List<DonHang>> danhSach() async {
    soGoi++;
    if (hong) throw Exception('mất mạng');
    return ds;
  }
  @override
  Future<void> huy(int id) async => ds = [for (final d in ds) if (d.id != id) d];
}

void main() {
  test('chương 8', () {
    fakeAsync((dh) {
      final kho = KhoGia();
      final c = ProviderContainer(overrides: [donHangRepoProvider.overrideWithValue(kho)]);
      final nhan = <String>[];
      c.listen(danhSachDonProvider, (_, s) => nhan.add('$s'), fireImmediately: true);
      dh.flushMicrotasks();
      final sauTai = c.read(danhSachDonProvider).value!.length;
      c.read(danhSachDonProvider.notifier).huy(1);
      dh.elapse(const Duration(milliseconds: 1));
      debugPrint('KET_QUA 8 | đầu: ${nhan.first} | sau tải: $sauTai đơn | sau hủy: ${c.read(danhSachDonProvider).value!.length} đơn');
      c.dispose();

      final k2 = KhoGia()..hong = true;
      final d = ProviderContainer(overrides: [donHangRepoProvider.overrideWithValue(k2)]);
      d.listen(danhSachDonProvider, (_, _) {});
      final moc = <int>[];
      var cu = 0;
      for (var ms = 0; ms <= 120000; ms += 100) {
        if (k2.soGoi != cu) { cu = k2.soGoi; moc.add(ms); }
        dh.elapse(const Duration(milliseconds: 100));
      }
      debugPrint('KET_QUA 8 | lỗi liên tục: ${k2.soGoi} lần gọi trong 120 s | thời điểm (ms): $moc | trạng thái: ${d.read(danhSachDonProvider).hasError}');
      d.dispose();
      dh.elapse(const Duration(seconds: 20));
    });
  });
}
