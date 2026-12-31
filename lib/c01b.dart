import 'package:material_ui/material_ui.dart';

import 'c01.dart';

class CauHinh {}
Future<CauHinh> docCauHinh() async => CauHinh();
class UngDung extends StatelessWidget {
  const UngDung({super.key, required this.cauHinh});
  final CauHinh cauHinh;
  @override
  Widget build(BuildContext context) => const SizedBox();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cauHinh = await docCauHinh();
  runApp(UngDung(cauHinh: cauHinh));
}

int tinhTien(int gia, {int soLuong = 1, required int giam}) =>
    gia * soLuong * (100 - giam) ~/ 100;

List<String> nhanHang(List<SanPham> ds, {bool coKhuyenMai = false}) => [
      if (coKhuyenMai) 'Khuyến mại',
      for (final sp in ds)
        if (sp.gia > 0) '${sp.ten}: ${sp.gia} đ',
      ...const ['Hết danh sách'],
    ];

int tongGia(Iterable<SanPham> ds) =>
    ds.where((sp) => sp.gia > 0).fold(0, (t, sp) => t + sp.gia);

class HoSo {
  String? bietDanh;

  int get doDai {
    if (bietDanh case final ten?) return ten.length;
    return 0;
  }
}

mixin GhiNhatKy {
  final List<String> nhatKy = [];
  String get nguon;

  void ghi(String noiDung) => nhatKy.add('[$nguon] $noiDung');
}

mixin DemLanGhi on GhiNhatKy {
  int soLan = 0;

  @override
  void ghi(String noiDung) {
    soLan++;
    super.ghi(noiDung);
  }
}

class KhoHang with GhiNhatKy, DemLanGhi {
  @override
  String get nguon => 'kho';

  void nhap(String ten) => ghi('nhập $ten');
}

extension DinhDangTien on int {
  String get vnd {
    final so = toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return '$so đ';
  }
}

extension type const MaSanPham(int giaTri) {
  bool get hopLe => giaTri > 0;
}

String docDiaChi(Object? json) => switch (json) {
      {'tinh': final String tinh, 'xa': final String xa} => '$xa, $tinh',
      {'tinh': final String tinh} => tinh,
      _ => 'Chưa có địa chỉ',
    };

String xepLoai(double diem) => switch (diem) {
      < 0 || > 10 => 'Không hợp lệ',
      >= 8.5 => 'Giỏi',
      >= 7 => 'Khá',
      final d when d >= 5.5 => 'Trung bình',
      _ => 'Yếu',
    };

(List<int>, List<int>, List<int>) saoChep() {
  final a = [1, 2];
  final b = a;              // cùng một danh sách
  final c = [...a];         // danh sách mới
  b.add(3);
  return (a, b, c);         // ([1, 2, 3], [1, 2, 3], [1, 2])
}
