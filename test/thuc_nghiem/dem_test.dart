// Các thực nghiệm đếm: kết quả không phụ thuộc tốc độ máy.
// Chạy: flutter test test/thuc_nghiem/dem_test.dart
import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart' as bc;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sach/c04.dart' show KhoPhien, XacThucInterceptor;
import 'package:sach/c07.dart' show GioHang;

void ghi(String s) => debugPrint('KET_QUA $s');

// ---------- Chương 2
class ODanhDau extends StatefulWidget {
  const ODanhDau(this.ten, {super.key});
  final String ten;
  @override
  State<ODanhDau> createState() => _ODanhDauState();
}
class _ODanhDauState extends State<ODanhDau> {
  static int soLanTao = 0;
  bool chon = false;
  @override
  void initState() {
    super.initState();
    soLanTao++;
  }
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => setState(() => chon = !chon),
        child: Text('${widget.ten}:${chon ? 'x' : '-'}', textDirection: TextDirection.ltr),
      );
}

// ---------- Chương 4
class Phien implements KhoPhien {
  Phien({this.duoc = true});
  final bool duoc;
  String token = 'cu';
  int soLan = 0;
  @override
  Future<String?> get accessToken async => token;
  @override
  Future<bool> lamMoi() async {
    soLan++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (duoc) token = 'moi';
    return duoc;
  }
}
class InterceptorThuong extends Interceptor {
  InterceptorThuong(this.gui, this.phien);
  final Dio gui;
  final Phien phien;
  @override
  Future<void> onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    o.headers['Authorization'] = 'Bearer ${await phien.accessToken}';
    h.next(o);
  }
  @override
  Future<void> onError(DioException e, ErrorInterceptorHandler h) async {
    if (e.response?.statusCode != 401 || !await phien.lamMoi()) return h.next(e);
    final o = e.requestOptions..headers['Authorization'] = 'Bearer ${await phien.accessToken}';
    h.resolve(await gui.fetch<dynamic>(o));
  }
}

// ---------- Chương 7
int dungManHinh = 0, dungDong = 0;
class DongSanPham extends StatelessWidget {
  const DongSanPham(this.id, this.cach, {super.key});
  final int id;
  final String cach;
  @override
  Widget build(BuildContext context) {
    dungDong++;
    final sl = switch (cach) {
      'watch dòng' => context.watch<GioHang>().dong[id] ?? 0,
      'select dòng' => context.select((GioHang g) => g.dong[id] ?? 0),
      _ => 0,
    };
    return Text('$id: $sl');
  }
}
class ManHinh extends StatelessWidget {
  const ManHinh(this.cach, {super.key});
  final String cach;
  @override
  Widget build(BuildContext context) {
    dungManHinh++;
    if (cach == 'watch màn hình') context.watch<GioHang>();
    return SingleChildScrollView(child: Column(children: [
      for (var i = 0; i < 100; i++) DongSanPham(i, cach),
    ]));
  }
}

// ---------- Chương 9
class TimBloc extends Bloc<String, String> {
  TimBloc(EventTransformer<String> t) : super('') {
    on<String>((tu, emit) async {
      soGoi++;
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!emit.isDone) emit(tu);
    }, transformer: t);
  }
  int soGoi = 0;
}

class DemCubit extends Cubit<int> {
  DemCubit() : super(0);
  void tang() => emit(state + 1);
}

void main() {
  testWidgets('chương 2', (t) async {
    for (final (ten, khoa) in <(String, Key? Function(String))>[
      ('không khóa', (_) => null),
      ('ValueKey', ValueKey.new),
      ('UniqueKey', (_) => UniqueKey()),
    ]) {
      Widget ds(List<String> d) => Column(children: [for (final s in d) ODanhDau(s, key: khoa(s))]);
      await t.pumpWidget(ds(['A', 'B', 'C', 'D', 'E']));
      await t.tap(find.text('A:-'));
      _ODanhDauState.soLanTao = 0;
      await t.pumpWidget(ds(['E', 'D', 'C', 'B', 'A']));
      final chu = t.widgetList<Text>(find.byType(Text)).map((x) => x.data).join(' ');
      ghi('2 | $ten | $chu | State tạo mới: ${_ODanhDauState.soLanTao}');
      await t.pumpWidget(const SizedBox());
    }
  });

  test('chương 4', () async {
    HttpOverrides.global = null;
    var so401 = 0, tong = 0;
    final s = await HttpServer.bind('127.0.0.1', 0);
    s.listen((r) async {
      tong++;
      if (r.headers.value('authorization') != 'Bearer moi') {
        so401++;
        r.response.statusCode = 401;
      }
      await r.response.close();
    });
    for (final (ten, hangDoi, duoc) in [
      ('Interceptor thường', false, true),
      ('QueuedInterceptor có so sánh token', true, true),
      ('QueuedInterceptor, cấp lại thất bại', true, false),
    ]) {
      so401 = tong = 0;
      final p = Phien(duoc: duoc);
      final o = BaseOptions(baseUrl: 'http://127.0.0.1:${s.port}');
      final d = Dio(o);
      d.interceptors.add(hangDoi ? XacThucInterceptor(Dio(o), p) : InterceptorThuong(Dio(o), p));
      var dat = 0;
      await Future.wait([
        for (var i = 0; i < 5; i++)
          d.get<dynamic>('/$i').then((_) { dat++; }, onError: (_) {}),
      ]);
      ghi('4 | $ten | cấp lại: ${p.soLan} | yêu cầu: $tong | 401: $so401 | thành công: $dat');
    }
    await s.close(force: true);
  });

  testWidgets('chương 7', (t) async {
    for (final cach in ['watch màn hình', 'watch dòng', 'select dòng']) {
      final g = GioHang();
      await t.pumpWidget(MaterialApp(home: ChangeNotifierProvider.value(value: g, child: Material(child: ManHinh(cach)))));
      dungManHinh = dungDong = 0;
      g.them(3);
      await t.pump();
      ghi('7 | $cach | màn hình: $dungManHinh | dòng: $dungDong');
      await t.pumpWidget(const SizedBox());
    }
  });

  test('chương 9', () async {
    for (final (ten, bd) in <(String, EventTransformer<String>)>[
      ('concurrent', bc.concurrent()),
      ('restartable', bc.restartable()),
      ('droppable', bc.droppable()),
      ('sequential', bc.sequential()),
    ]) {
      final b = TimBloc(bd);
      final phat = <String>[];
      final dk = b.stream.listen(phat.add);
      final dem = Stopwatch()..start();
      var cuoi = 0;
      dk.onData((s) { phat.add(s); cuoi = dem.elapsedMilliseconds; });
      const tu = 'bút chì ';
      for (var i = 1; i <= 8; i++) {
        b.add(tu.substring(0, i));
        await Future<void>.delayed(const Duration(milliseconds: 125));
      }
      await Future<void>.delayed(const Duration(milliseconds: 4000));
      ghi('9 | $ten | gọi: ${b.soGoi} | trạng thái phát: ${phat.length} | cuối: "${b.state}" (${b.state.length} ký tự) | xong sau ~$cuoi ms');
      await b.close();
    }
  }, timeout: const Timeout(Duration(minutes: 1)));

  test('chương 13', () async {
    final g = GetIt.asNewInstance()..registerLazySingleton(DemCubit.new);
    g<DemCubit>().tang();
    await g<DemCubit>().close();
    try {
      g<DemCubit>().tang();
    } catch (e) {
      ghi('13 | singleton | $e');
    }
    final h = GetIt.asNewInstance()..registerFactory(DemCubit.new);
    h<DemCubit>()..tang()..close();
    ghi('13 | registerFactory | lần mở thứ hai, trạng thái: ${(h<DemCubit>()..tang()).state}');
  });
}
