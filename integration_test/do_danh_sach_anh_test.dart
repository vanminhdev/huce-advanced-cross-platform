// Thực nghiệm Chương 15: danh sách 500 ảnh 4000 x 3000. Chạy trên thiết bị thật:
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/do_danh_sach_anh_test.dart -d <mã thiết bị>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const soAnh = int.fromEnvironment('SO_ANH', defaultValue: 500);

void ghi(String s) => debugPrint('KET_QUA $s');

Future<List<File>> taoAnh(Directory d) async {
  final ghiHinh = ui.PictureRecorder();
  final c = Canvas(ghiHinh);
  const r = Rect.fromLTWH(0, 0, 4000, 3000);
  c.drawRect(r, Paint()..shader = const LinearGradient(colors: [Colors.blue, Colors.orange]).createShader(r));
  for (var i = 0; i < 200; i++) {
    c.drawCircle(Offset(i * 397 % 4000, i * 211 % 3000), 40.0 + i % 90, Paint()..color = Color(0x60000000 + i * 65793));
  }
  final anh = await ghiHinh.endRecording().toImage(4000, 3000);
  final b = (await anh.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  anh.dispose();
  final goc = await File('${d.path}/goc.png').writeAsBytes(b);
  return [for (var i = 0; i < soAnh; i++) await goc.copy('${d.path}/$i.png')];
}

class NhanTinh extends StatelessWidget {
  const NhanTinh({super.key});
  @override
  Widget build(BuildContext context) => const Row(children: [Icon(Icons.star), Text('Còn hàng')]);
}

Widget danhSach(List<File> f, {required bool nho, required bool hang, required bool cao}) => MaterialApp(
      home: Scaffold(
        body: ListView.builder(
          itemCount: f.length,
          itemExtent: cao ? 88 : null,
          itemBuilder: (context, i) => SizedBox(
            height: 88,
            child: Row(children: [
              Image.file(f[i],
                  width: 72, height: 72, fit: BoxFit.cover,
                  cacheWidth: nho ? (72 * MediaQuery.devicePixelRatioOf(context)).round() : null),
              Expanded(child: Text('Sản phẩm $i')),
              // ignore: prefer_const_constructors
              if (hang) const NhanTinh() else NhanTinh(key: ValueKey(i)),
            ]),
          ),
        ),
      ),
    );

void main() {
  final rang = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  rang.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('chương 15', (t) async {
    final thuMuc = await Directory.systemTemp.createTemp('anh');
    final f = (await t.runAsync(() => taoAnh(thuMuc)))!;
    for (final (ten, nho, hang, cao) in [
      ('gốc', false, false, false),
      ('thêm cacheWidth', true, false, false),
      ('thêm const', true, true, false),
      ('thêm itemExtent', true, true, true),
    ]) {
      imageCache..clear()..clearLiveImages();
      await t.pumpWidget(danhSach(f, nho: nho, hang: hang, cao: cao));
      await t.pump(const Duration(seconds: 1));
      final khung = <ui.FrameTiming>[];
      var dinh = 0;
      void nhan(List<ui.FrameTiming> l) {
        khung.addAll(l);
        if (ProcessInfo.currentRss > dinh) dinh = ProcessInfo.currentRss;
      }
      rang.addTimingsCallback(nhan);
      for (var i = 0; i < 6; i++) {
        await t.fling(find.byType(ListView), const Offset(0, -500), 4000);
        await t.pump(const Duration(milliseconds: 1200));
      }
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      rang.removeTimingsCallback(nhan);
      double p90(Duration Function(ui.FrameTiming) g) {
        final a = [for (final k in khung) g(k).inMicroseconds / 1000]..sort();
        return a.isEmpty ? double.nan : a[(a.length * 0.9).floor().clamp(0, a.length - 1)];
      }
      final rot = khung.where((k) => k.buildDuration.inMicroseconds > 16667 || k.rasterDuration.inMicroseconds > 16667).length;
      ghi('15 | $ten | p90 giao diện ${p90((k) => k.buildDuration).toStringAsFixed(1)} ms | p90 dựng hình ${p90((k) => k.rasterDuration).toStringAsFixed(1)} ms | quá 16,7 ms: $rot/${khung.length} | RSS đỉnh ${dinh >> 20} MiB');
    }
    await thuMuc.delete(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
