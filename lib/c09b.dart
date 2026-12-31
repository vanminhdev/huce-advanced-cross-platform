import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum BuocGui { nhap, dangGui, xong, loi }

class DangKyState extends Equatable {
  const DangKyState({this.email = '', this.buoc = BuocGui.nhap});
  final String email;
  final BuocGui buoc;

  bool get guiDuoc => email.contains('@') && buoc != BuocGui.dangGui;

  DangKyState copyWith({String? email, BuocGui? buoc}) => DangKyState(
        email: email ?? this.email,
        buoc: buoc ?? this.buoc,
      );

  @override
  List<Object?> get props => [email, buoc];
}

class DangKyCubit extends Cubit<DangKyState> {
  DangKyCubit(this._gui) : super(const DangKyState());
  final Future<bool> Function(String email) _gui;

  void nhapEmail(String s) =>
      emit(state.copyWith(email: s.trim(), buoc: BuocGui.nhap));

  Future<void> gui() async {
    if (!state.guiDuoc) return;
    emit(state.copyWith(buoc: BuocGui.dangGui));
    final duoc = await _gui(state.email);
    if (isClosed) return;
    emit(state.copyWith(buoc: duoc ? BuocGui.xong : BuocGui.loi));
  }
}

sealed class GioEvent {}
class ThemMuc extends GioEvent {
  ThemMuc(this.id);
  final int id;
}
class XoaMuc extends GioEvent {
  XoaMuc(this.id);
  final int id;
}

class GioBloc extends Bloc<GioEvent, List<int>> {
  GioBloc(this._luu) : super(const []) {
    on<GioEvent>(_xuLy, transformer: sequential());
  }
  final Future<void> Function(List<int>) _luu;

  Future<void> _xuLy(GioEvent e, Emitter<List<int>> emit) async {
    final moi = switch (e) {
      ThemMuc(:final id) => [...state, id],
      XoaMuc(:final id) => [for (final x in state) if (x != id) x],
    };
    await _luu(moi);
    emit(moi);
  }
}

class DangKyPage extends StatelessWidget {
  const DangKyPage({super.key, required this.gui});
  final Future<bool> Function(String) gui;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => DangKyCubit(gui),
        child: const _BieuMau(),
      );
}

class _BieuMau extends StatelessWidget {
  const _BieuMau();

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<DangKyCubit, DangKyState>(
        listenWhen: (cu, moi) => cu.buoc != moi.buoc,
        listener: (context, s) {
          if (s.buoc != BuocGui.loi) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không gửi được')),
          );
        },
        builder: (context, s) => Column(children: [
          TextField(onChanged: context.read<DangKyCubit>().nhapEmail),
          FilledButton(
            onPressed: s.guiDuoc ? context.read<DangKyCubit>().gui : null,
            child: Text(
              s.buoc == BuocGui.dangGui ? 'Đang gửi' : 'Đăng ký'),
          ),
        ]),
      );
}

class NhatKyBloc extends BlocObserver {
  NhatKyBloc(this._ghi);
  final void Function(String) _ghi;

  @override
  void onTransition(Bloc<dynamic, dynamic> b, Transition<dynamic, dynamic> t) {
    super.onTransition(b, t);
    _ghi('${b.runtimeType}: ${t.event.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> b, Object loi, StackTrace vet) {
    _ghi('${b.runtimeType}: lỗi $loi');
    super.onError(b, loi, vet);
  }
}

void kiemThuDangKy() {
  blocTest<DangKyCubit, DangKyState>(
    'gửi thất bại vẫn giữ email',
    build: () => DangKyCubit((_) async => false),
    seed: () => const DangKyState(email: 'an@huce.edu.vn'),
    act: (c) => c.gui(),
    expect: () => const [
      DangKyState(email: 'an@huce.edu.vn', buoc: BuocGui.dangGui),
      DangKyState(email: 'an@huce.edu.vn', buoc: BuocGui.loi),
    ],
  );
}
