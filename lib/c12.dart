import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'c06.dart' show CoSoDuLieu;
import 'c11.dart';

class SanPhamEntity {
  const SanPhamEntity({required this.id, required this.ten, required this.gia, required this.conHang});
  final int id, gia;
  final String ten;
  final bool conHang;
}
class SanPhamModel {
  const SanPhamModel(this.id, this.tenSanPham, this.giaBan, this.giaNiemYet, this.soLuongTon);
  final int id, giaNiemYet, soLuongTon;
  final int? giaBan;
  final String tenSanPham;
}
abstract interface class SanPhamRepository {
  Stream<List<SanPhamEntity>> theoDoi();
  Future<KetQua<void>> lamMoi();
}
class SanPhamRemote {
  SanPhamRemote(this.dio);
  final Dio dio;
  Future<List<SanPhamModel>> danhSach() async {
    await dio.get<dynamic>('/san-pham');
    return const [SanPhamModel(1, ' Bút ', null, 5, 1)];
  }
}
class SanPhamLocal {
  SanPhamLocal(this.db);
  final CoSoDuLieu db;
  final _c = StreamController<List<SanPhamModel>>.broadcast();
  Stream<List<SanPhamModel>> theoDoi() => _c.stream;
  Future<void> thayTatCa(List<SanPhamModel> ds) async => _c.add(ds);
}
class SanPhamState {
  const SanPhamState({this.ds = const [], this.dangTai = false, this.loi});
  final List<SanPhamEntity> ds;
  final bool dangTai;
  final LoiUngDung? loi;
  SanPhamState copyWith({List<SanPhamEntity>? ds, bool? dangTai, LoiUngDung? loi, bool xoaLoi = false}) =>
      SanPhamState(ds: ds ?? this.ds, dangTai: dangTai ?? this.dangTai, loi: xoaLoi ? null : loi ?? this.loi);
}

extension SanPhamModelX on SanPhamModel {
  SanPhamEntity toEntity() => SanPhamEntity(
        id: id,
        ten: tenSanPham.trim(),
        gia: giaBan ?? giaNiemYet,
        conHang: soLuongTon > 0,
      );
}

class SanPhamRepositoryImpl implements SanPhamRepository {
  SanPhamRepositoryImpl(this._xa, this._cucBo);
  final SanPhamRemote _xa;
  final SanPhamLocal _cucBo;

  @override
  Stream<List<SanPhamEntity>> theoDoi() => _cucBo
      .theoDoi()
      .map((ds) => [for (final m in ds) m.toEntity()]);

  @override
  Future<KetQua<void>> lamMoi() async {
    try {
      await _cucBo.thayTatCa(await _xa.danhSach());
      return const ThanhCong(null);
    } on DioException catch (e) {
      return ThatBai(_doiLoi(e));
    }
  }

  LoiUngDung _doiLoi(DioException e) => switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const MatKetNoi(),
        _ when e.response?.statusCode == 401 => const HetPhien(),
        _ => const LoiMayChu(),
      };
}

class SanPhamCubit extends Cubit<SanPhamState> {
  SanPhamCubit(this._repo) : super(const SanPhamState()) {
    _dangKy = _repo.theoDoi().listen(
          (ds) => emit(state.copyWith(ds: ds)),
        );
    lamMoi();
  }
  final SanPhamRepository _repo;
  late final StreamSubscription<List<SanPhamEntity>> _dangKy;

  Future<void> lamMoi() async {
    emit(state.copyWith(dangTai: true, xoaLoi: true));
    final kq = await _repo.lamMoi();
    if (isClosed) return;
    emit(switch (kq) {
      ThanhCong() => state.copyWith(dangTai: false),
      ThatBai(:final loi) => state.copyWith(dangTai: false, loi: loi),
    });
  }

  @override
  Future<void> close() async {
    await _dangKy.cancel();
    return super.close();
  }
}
