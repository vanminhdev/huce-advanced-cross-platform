import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'c01.dart';

class LoiMang implements Exception {
  LoiMang(this.thongBao);
  final String thongBao;
}

abstract interface class SanPhamRepository {
  Future<List<SanPham>> danhSach();
  Future<List<SanPham>> tim(String s);
}

sealed class TimKiemState {
  const TimKiemState();
}
class TimKiemRong extends TimKiemState {
  const TimKiemRong();
}
class TimKiemDangTai extends TimKiemState {
  const TimKiemDangTai();
}
class TimKiemXong extends TimKiemState {
  const TimKiemXong(this.ds);
  final List<SanPham> ds;
}

sealed class SanPhamState {
  const SanPhamState();
}
class SanPhamDangTai extends SanPhamState {
  const SanPhamDangTai();
}
class SanPhamXong extends SanPhamState {
  const SanPhamXong(this.ds);
  final List<SanPham> ds;
}
class SanPhamLoi extends SanPhamState {
  const SanPhamLoi(this.thongBao);
  final String thongBao;
}

class SanPhamCubit extends Cubit<SanPhamState> {
  SanPhamCubit(this._repo) : super(const SanPhamDangTai());
  final SanPhamRepository _repo;

  Future<void> tai() async {
    emit(const SanPhamDangTai());
    try {
      final ds = await _repo.danhSach();
      if (!isClosed) emit(SanPhamXong(ds));
    } on LoiMang catch (e) {
      if (!isClosed) emit(SanPhamLoi(e.thongBao));
    }
  }
}

sealed class TimKiemEvent {}
class TuKhoaDoi extends TimKiemEvent {
  TuKhoaDoi(this.tuKhoa);
  final String tuKhoa;
}

class TimKiemBloc extends Bloc<TimKiemEvent, TimKiemState> {
  TimKiemBloc(this._repo) : super(const TimKiemRong()) {
    on<TuKhoaDoi>(_khiDoi, transformer: restartable());
  }
  final SanPhamRepository _repo;

  Future<void> _khiDoi(TuKhoaDoi e, Emitter<TimKiemState> emit) async {
    if (e.tuKhoa.trim().isEmpty) return emit(const TimKiemRong());
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (emit.isDone) return;
    emit(const TimKiemDangTai());
    final kq = await _repo.tim(e.tuKhoa);
    if (!emit.isDone) emit(TimKiemXong(kq));
  }
}
