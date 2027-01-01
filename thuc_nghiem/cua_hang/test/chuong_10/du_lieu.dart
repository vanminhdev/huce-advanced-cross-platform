import 'package:cua_hang/man_hinh/don.dart';

final bayGio = DateTime(2027, 1, 1, 12);

class DonServiceGia implements DonService {
  bool loi = false;
  final daHuy = <int>[];

  @override
  Future<List<Don>> danhSach() async {
    if (loi) throw Exception('mất mạng');
    return [
      Don(id: 1, khach: 'An', tong: 1200000, taoLuc: bayGio.subtract(const Duration(hours: 2))),
      Don(id: 2, khach: 'Bình', tong: 300000, taoLuc: bayGio.subtract(const Duration(hours: 25))),
      Don(id: 3, khach: 'Chi', tong: 500000, taoLuc: bayGio.subtract(const Duration(days: 3)), trangThai: TrangThai.daGiao),
      Don(id: 4, khach: 'An', tong: 90000, taoLuc: bayGio.subtract(const Duration(days: 4)), trangThai: TrangThai.daHuy),
    ];
  }

  @override
  Future<void> huy(int id) async {
    if (loi) throw Exception('mất mạng');
    daHuy.add(id);
  }
}
