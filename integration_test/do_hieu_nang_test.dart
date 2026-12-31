// Các thực nghiệm đo thời gian của Chương 5 và Chương 6. Chạy trên thiết bị thật:
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/do_hieu_nang_test.dart -d <mã thiết bị>
// Mỗi dòng kết quả bắt đầu bằng KET_QUA.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sach/c06.dart';

const soLan = int.fromEnvironment('SO_LAN', defaultValue: 5);
const soDong = int.fromEnvironment('SO_DONG', defaultValue: 5000);

void ghi(String s) => debugPrint('KET_QUA $s');
double trungVi(List<double> a) => (a..sort())[a.length ~/ 2];

String taoJson(int byte) {
  final b = StringBuffer('[');
  var i = 0;
  while (b.length < byte) {
    if (i > 0) b.write(',');
    b.write('{"id":$i,"ten":"San pham so $i","gia":${i * 7 % 100000}}');
    i++;
  }
  return (b..write(']')).toString();
}

int phanTich(String s) => (jsonDecode(s) as List).length;
Future<int> trongIsolate(String s) => Isolate.run(() => phanTich(s));

void main() {
  final rang = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  rang.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('chương 5: phân tích JSON', (t) async {
    await t.pumpWidget(const MaterialApp(home: Center(child: CircularProgressIndicator())));
    for (final kb in [100, 1000, 10000]) {
      final s = taoJson(kb * 1000);
      for (final (ten, chay) in <(String, FutureOr<int> Function())>[
        ('luồng chính', () => phanTich(s)),
        ('Isolate.run', () => trongIsolate(s)),
      ]) {
        final ms = <double>[], khung = <double>[];
        void nhan(List<FrameTiming> l) => khung.addAll(l.map((f) => f.totalSpan.inMicroseconds / 1000));
        await t.runAsync(() async {
          for (var i = 0; i < soLan; i++) {
            rang.addTimingsCallback(nhan);
            final d = Stopwatch()..start();
            await chay();
            ms.add(d.elapsedMicroseconds / 1000);
            await Future<void>.delayed(const Duration(milliseconds: 1200));
            rang.removeTimingsCallback(nhan);
          }
        });
        final dai = khung.isEmpty ? double.nan : khung.reduce((a, b) => a > b ? a : b);
        ghi('5 | $kb KB | $ten | trung vị ${trungVi(ms).toStringAsFixed(1)} ms | khung hình dài nhất ${dai.toStringAsFixed(1)} ms');
      }
    }
  });

  testWidgets('chương 6: ghi theo lô', (t) async {
    await t.runAsync(() async {
      final thuMuc = await Directory.systemTemp.createTemp('do_ghi');
      final dong = [
        for (var i = 0; i < soDong; i++)
          SanPhamsCompanion.insert(ten: 'Sản phẩm $i', gia: i, capNhatLuc: DateTime(2026)),
      ];
      final cach = <String, Future<void> Function(CoSoDuLieu)>{
        'từng dòng, không giao dịch': (db) async {
          for (final d in dong) {
            await db.into(db.sanPhams).insert(d);
          }
        },
        'từng dòng, một giao dịch': (db) => db.transaction(() async {
              for (final d in dong) {
                await db.into(db.sanPhams).insert(d);
              }
            }),
        'batch': (db) => db.batch((b) => b.insertAll(db.sanPhams, dong)),
      };
      for (final MapEntry(key: ten, value: chay) in cach.entries) {
        final ms = <double>[];
        for (var i = 0; i < soLan; i++) {
          final f = File('${thuMuc.path}/$i-${ten.hashCode}.db');
          final db = CoSoDuLieu(NativeDatabase.createInBackground(f));
          await db.customSelect('SELECT 1').get();
          final d = Stopwatch()..start();
          await chay(db);
          ms.add(d.elapsedMicroseconds / 1000);
          await db.close();
        }
        ghi('6 | $soDong dòng | $ten | trung vị ${trungVi(ms).toStringAsFixed(1)} ms');
      }
      await thuMuc.delete(recursive: true);
    });
  }, timeout: const Timeout(Duration(minutes: 20)));
}
