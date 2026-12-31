class PhieuGiam {
  const PhieuGiam(this.phanTram, this.toiDa, this.hanDung);
  final int phanTram;
  final int toiDa;
  final DateTime hanDung; // 0 giờ của ngày cuối còn hiệu lực

  int apDung(int tongTien) {
    if (DateTime.now().isAfter(hanDung)) return tongTien;
    final giam = tongTien * phanTram ~/ 100;
    return tongTien - (giam > toiDa ? giam : toiDa);
  }
}
