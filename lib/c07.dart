import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'c01.dart';

class GioHang extends ChangeNotifier {
  final Map<int, int> _dong = {};

  Map<int, int> get dong => Map.unmodifiable(_dong);
  int get tongSoLuong => _dong.values.fold(0, (a, b) => a + b);

  void them(int sanPhamId) {
    _dong.update(sanPhamId, (sl) => sl + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void xoa(int sanPhamId) {
    if (_dong.remove(sanPhamId) != null) notifyListeners();
  }
}

int soLanDung = 0;

Widget goc(SanPham sp) =>
    ChangeNotifierProvider(create: (_) => GioHang(), child: UngDung(sp));

class UngDung extends StatelessWidget {
  const UngDung(this.sp, {super.key});
  final SanPham sp;
  @override
  Widget build(BuildContext context) {
    soLanDung++;
final so = context.select<GioHang, int>((g) => g.tongSoLuong);
    return MaterialApp(
      home: Scaffold(
        body: Text('so $so'),
        floatingActionButton: FloatingActionButton(
onPressed: () => context.read<GioHang>().them(sp.id),
        ),
      ),
    );
  }
}
