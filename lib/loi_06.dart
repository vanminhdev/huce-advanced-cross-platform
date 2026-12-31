import 'c06.dart';

extension KhoSanPham on CoSoDuLieu {
  Future<List<String>> timTen(String tu) => customSelect(
        "SELECT ten FROM san_phams WHERE ten LIKE '%$tu%'",
      ).map((r) => r.read<String>('ten')).get();

  Future<void> doiGia(Map<int, int> giaMoi) async {
    for (final MapEntry(key: id, value: gia) in giaMoi.entries) {
      if (gia < 0) throw ArgumentError('Giá âm: $gia');
      await customStatement(
        'UPDATE san_phams SET gia = ? WHERE id = ?',
        [gia, id],
      );
    }
  }
}
