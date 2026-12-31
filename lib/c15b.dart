import 'dart:async';
import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'c06.dart' show SanPham;

class GioHang extends ChangeNotifier {
  int soMon = 2;
  String ghiChu = '';
  void doiGhiChu(String s) { ghiChu = s; notifyListeners(); }
  void them() { soMon++; notifyListeners(); }
}

List<SanPham> locSanPham(List<SanPham> ds, String tu) =>
    Timeline.timeSync('locSanPham', () {
      final t = tu.toLowerCase();
      return [
        for (final s in ds)
          if (s.ten.toLowerCase().contains(t)) s,
      ];
    });

class SoLuongRong extends StatelessWidget {
  const SoLuongRong({super.key});
  static int soLanDung = 0;

  @override
  Widget build(BuildContext context) {
    soLanDung++;
    return Text('${context.watch<GioHang>().soMon} món');
  }
}

class SoLuongHep extends StatelessWidget {
  const SoLuongHep({super.key});
  static int soLanDung = 0;

  @override
  Widget build(BuildContext context) {
    soLanDung++;
    final n = context.select((GioHang g) => g.soMon);
    return Text('$n món');
  }
}

class DongHoTrenNen extends StatelessWidget {
  const DongHoTrenNen({
    super.key,
    required this.nen,
    required this.kim,
  });
  final CustomPainter nen;
  final CustomPainter kim;

  @override
  Widget build(BuildContext context) => Stack(children: [
        RepaintBoundary(
          child: CustomPaint(painter: nen, size: const Size(200, 200)),
        ),
        CustomPaint(painter: kim, size: const Size(200, 200)),
      ]);
}

void cauHinhDemAnh({required bool mayYeu}) {
  PaintingBinding.instance.imageCache
    ..maximumSize = mayYeu ? 200 : 1000
    ..maximumSizeBytes = (mayYeu ? 40 : 100) * 1024 * 1024;
}

class AnhNho extends StatelessWidget {
  const AnhNho({super.key, required this.anh, this.canh = 72});
  final ImageProvider anh;
  final double canh;

  @override
  Widget build(BuildContext context) {
    final rong = (canh * MediaQuery.devicePixelRatioOf(context)).round();
    return Image(
      image: ResizeImage(anh, width: rong),
      width: canh,
      height: canh,
      fit: BoxFit.cover,
    );
  }
}

Future<void> khoiDongNhanh({
  required Future<void> Function() docCaiDat,
  required Future<void> Function() viecPhu,
  required Widget ungDung,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await docCaiDat();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(viecPhu());
  });
  runApp(ungDung);
}
