enum TrangThai { moi, dangGiao, daGiao, daHuy }

class Don {
  const Don({
    required this.id,
    required this.khach,
    required this.tong,
    required this.taoLuc,
    this.trangThai = TrangThai.moi,
  });
  final int id;
  final String khach;
  final int tong;
  final DateTime taoLuc;
  final TrangThai trangThai;

  Don doiTrangThai(TrangThai t) => Don(
      id: id, khach: khach, tong: tong, taoLuc: taoLuc, trangThai: t);
}

abstract interface class DonService {
  Future<List<Don>> danhSach();
  Future<void> huy(int id);
}
