import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show BlocProvider, ReadContext;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

class Dem extends Cubit<int> {
  Dem() : super(0);
  void tang() => emit(state + 1);
  void phatLai() => emit(state);
}

class B extends Bloc<int, int> {
  B(EventTransformer<int>? t) : super(0) {
    on<int>((e, emit) async {
      goi.add(e);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      emit(e);
    }, transformer: t);
  }
  final goi = <int>[];
}

void main() {
  testWidgets('9, 13: Cubit singleton đã đóng khi mở lại màn hình', (t) async {
    final g = GetIt.asNewInstance()..registerLazySingleton(Dem.new);
    late BuildContext ctx;
    Widget trang() => BlocProvider(
        create: (_) => g<Dem>(),
        child: Builder(builder: (c) {
          c.read<Dem>();
          ctx = c;
          return const SizedBox();
        }));
    await t.pumpWidget(trang());
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(trang());
    expect(ctx.read<Dem>().isClosed, true);
    expect(ctx.read<Dem>().tang, throwsStateError);
  });

  test('9: phát lại trạng thái bằng nhau bị bỏ qua', () async {
    final c = Dem();
    final ra = <int>[];
    c.stream.listen(ra.add);
    c.tang();
    c.phatLai();
    await c.close();
    expect(ra, [1]);
  });

  test('9: chính sách xử lý sự kiện', () async {
    Future<(int, int)> chay(EventTransformer<int>? f) async {
      final b = B(f);
      for (var i = 1; i <= 3; i++) {
        b.add(i);
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return (b.goi.length, b.state);
    }

    expect(await chay(null), (3, 3));
    expect(await chay(restartable()), (3, 3));
    expect(await chay(droppable()), (1, 1));
    expect(await chay(sequential()), (3, 3));
  });
}
