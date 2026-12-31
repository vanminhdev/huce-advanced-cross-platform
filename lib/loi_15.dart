import 'package:material_ui/material_ui.dart';

import 'c06.dart' show SanPham;

class DanhSachCham extends StatelessWidget {
  const DanhSachCham({super.key, required this.ds, required this.anh});
  final List<SanPham> ds;
  final ImageProvider Function(SanPham) anh;

  @override
  Widget build(BuildContext context) {
    final daXep = [...ds]..sort((a, b) => a.ten.compareTo(b.ten));
    return SingleChildScrollView(
      child: Column(children: [
        for (final s in daXep)
          ListTile(
            leading: Image(image: anh(s), width: 56, height: 56),
            title: Text(s.ten),
          ),
      ]),
    );
  }
}
