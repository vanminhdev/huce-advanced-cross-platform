import 'package:material_ui/material_ui.dart';

class AnhSanPham extends StatefulWidget {
  const AnhSanPham({super.key, required this.id, required this.tai});
  final int id;
  final Future<String> Function(int id) tai;

  @override
  State<AnhSanPham> createState() => _AnhSanPhamState();
}

class _AnhSanPhamState extends State<AnhSanPham> {
  late Future<String> _moTa;

  @override
  void initState() {
    super.initState();
    _moTa = widget.tai(widget.id);
  }

  @override
  void didUpdateWidget(AnhSanPham cu) {
    super.didUpdateWidget(cu);
    if (cu.id != widget.id) _moTa = widget.tai(widget.id);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _moTa,
        builder: (_, kq) => Text(kq.data ?? 'Đang tải'),
      );
}

class TrangChiTiet extends StatelessWidget {
  const TrangChiTiet({super.key, required this.ten, required this.nhanXet});
  final String ten;
  final List<String> nhanXet;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 240,
              flexibleSpace: FlexibleSpaceBar(title: Text(ten)),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Nhận xét'),
              ),
            ),
            SliverList.builder(
              itemCount: nhanXet.length,
              itemBuilder: (_, i) => ListTile(title: Text(nhanXet[i])),
            ),
          ],
        ),
      );
}

class SanPhamThichUng extends StatelessWidget {
  const SanPhamThichUng({
    super.key,
    required this.danhSach,
    required this.chiTiet,
  });
  final Widget danhSach;
  final Widget chiTiet;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, rang) => rang.maxWidth < 600
            ? danhSach
            : Row(children: [
                SizedBox(width: 280, child: danhSach),
                Expanded(child: chiTiet),
              ]),
      );
}

ThemeData taoChuDe(Brightness doSang) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1F4E79),
        brightness: doSang,
      ),
    );

Widget ungDung(Widget trang) => MaterialApp(
      theme: taoChuDe(Brightness.light),
      darkTheme: taoChuDe(Brightness.dark),
      home: trang,
    );
