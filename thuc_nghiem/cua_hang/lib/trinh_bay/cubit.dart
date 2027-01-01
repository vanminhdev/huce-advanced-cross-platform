import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mien/mien.dart';

class SanPhamState {
  const SanPhamState({this.ds = const [], this.dangTai = false, this.loi});
  final List<SanPham> ds;
  final bool dangTai;
  final LoiUngDung? loi;
}

class SanPhamCubit extends Cubit<SanPhamState> {
  SanPhamCubit(this._repo) : super(const SanPhamState()) {
    _dangKy = _repo.theoDoi().listen((ds) =>
        emit(SanPhamState(ds: ds, dangTai: state.dangTai, loi: state.loi)));
    lamMoi();
  }
  final SanPhamRepository _repo;
  late final StreamSubscription<List<SanPham>> _dangKy;

  Future<void> lamMoi() async {
    emit(SanPhamState(ds: state.ds, dangTai: true));
    final kq = await _repo.lamMoi();
    if (isClosed) return;
    emit(SanPhamState(
      ds: state.ds,
      loi: switch (kq) { ThatBai(:final loi) => loi, _ => null },
    ));
  }

  @override
  Future<void> close() async {
    await _dangKy.cancel();
    return super.close();
  }
}

class GioState {
  const GioState({
    this.gio = const GioHang(),
    this.loi,
    this.dangGui = false,
    this.don,
  });
  final GioHang gio;
  final LoiUngDung? loi;
  final bool dangGui;
  final DonHang? don;
}

class GioCubit extends Cubit<GioState> {
  GioCubit(this._datHang) : super(const GioState());
  final DatHang _datHang;

  void them(SanPham sp) => emit(switch (state.gio.them(sp)) {
        ThanhCong(duLieu: final gio) => GioState(gio: gio),
        ThatBai(:final loi) => GioState(gio: state.gio, loi: loi),
      });

  void bot(int id) => emit(GioState(gio: state.gio.bot(id)));

  Future<void> dat(String tinh) async {
    if (state.dangGui) return;
    final gio = state.gio;
    emit(GioState(gio: gio, dangGui: true));
    final kq = await _datHang(gio, tinh);
    if (isClosed) return;
    emit(switch (kq) {
      ThanhCong(duLieu: final don) => GioState(don: don),
      ThatBai(:final loi) => GioState(gio: gio, loi: loi),
    });
  }
}
