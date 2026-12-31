import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'c07.dart' show GioHang;

class BoDem extends StatelessWidget {
  const BoDem({super.key, required this.so, required this.onDoi});
  final int so;
  final ValueChanged<int> onDoi;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Giảm',
            onPressed: so > 0 ? () => onDoi(so - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          Text('$so'),
          IconButton(
            tooltip: 'Tăng',
            onPressed: () => onDoi(so + 1),
            icon: const Icon(Icons.add),
          ),
        ],
      );
}

class PhamViNgonNgu extends InheritedWidget {
  const PhamViNgonNgu({super.key, required this.ma, required super.child});
  final String ma;

  static String cua(BuildContext context) {
    final w = context.dependOnInheritedWidgetOfExactType<PhamViNgonNgu>();
    assert(w != null, 'Thiếu PhamViNgonNgu phía trên');
    return w!.ma;
  }

  @override
  bool updateShouldNotify(PhamViNgonNgu cu) => cu.ma != ma;
}

class NutGio extends StatelessWidget {
  const NutGio({super.key, required this.sanPhamId});
  final int sanPhamId;

  @override
  Widget build(BuildContext context) => Selector<GioHang, int>(
        selector: (_, gio) => gio.dong[sanPhamId] ?? 0,
        builder: (context, sl, child) => TextButton.icon(
          onPressed: () => context.read<GioHang>().them(sanPhamId),
          icon: child,
          label: Text(sl == 0 ? 'Thêm' : 'Đã có $sl'),
        ),
        child: const Icon(Icons.add_shopping_cart),
      );
}

class OMatKhau extends StatefulWidget {
  const OMatKhau({super.key});

  @override
  State<OMatKhau> createState() => _OMatKhauState();
}

class _OMatKhauState extends State<OMatKhau> {
  final _an = ValueNotifier(true);

  @override
  void dispose() {
    _an.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: _an,
        builder: (_, an, _) => TextField(
          obscureText: an,
          decoration: InputDecoration(
            suffixIcon: IconButton(
              tooltip: an ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
              icon: Icon(an ? Icons.visibility : Icons.visibility_off),
              onPressed: () => _an.value = !an,
            ),
          ),
        ),
      );
}

class PhienDangNhap extends ChangeNotifier {
  String? _ma;
  String? get ma => _ma;

  void dat(String? ma) {
    _ma = ma;
    notifyListeners();
  }
}

class GioTheoNguoiDung extends ChangeNotifier {
  String? _chu;
  final List<int> muc = [];

  void doiChu(String? chu) {
    if (chu == _chu) return;
    _chu = chu;
    muc.clear();
    notifyListeners();
  }

  void them(int id) {
    muc.add(id);
    notifyListeners();
  }
}

Widget cungCap({required Widget child}) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PhienDangNhap()),
        ChangeNotifierProxyProvider<PhienDangNhap, GioTheoNguoiDung>(
          create: (_) => GioTheoNguoiDung(),
          update: (_, phien, gio) => gio!..doiChu(phien.ma),
        ),
      ],
      child: child,
    );

void kiemThuGio() {
  final gio = GioHang();
  var soLanBao = 0;
  gio.addListener(() => soLanBao++);

  gio.them(1);
  gio.them(1);
  gio.xoa(2);               // không có trong giỏ, không thông báo

  expect(gio.tongSoLuong, 2);
  expect(soLanBao, 2);
}
