class GioHangCu {
  GioHangCu(this.gia, {this.giamGia});
  final List<int> gia;
  final int? giamGia;

  int tong() {
    gia.sort();
    final t = gia.reduce((a, b) => a + b);
    return giamGia == null ? t : t - giamGia!;
  }

  GioHangCu banSao() => GioHangCu(gia, giamGia: giamGia);
}
