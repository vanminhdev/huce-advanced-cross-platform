import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:get_it/get_it.dart';

import 'c06.dart' show CoSoDuLieu;
import 'c12.dart';

class CauHinh {
  const CauHinh(this.diaChiApi);
  final String diaChiApi;
}
Dio taoDio(String url) => Dio(BaseOptions(baseUrl: url));
NativeDatabase moKetNoi() => NativeDatabase.memory();

final getIt = GetIt.instance;

void dangKyPhuThuoc(CauHinh ch) {
  getIt
    ..registerLazySingleton<Dio>(() => taoDio(ch.diaChiApi))
    ..registerLazySingleton<CoSoDuLieu>(
      () => CoSoDuLieu(moKetNoi()),
      dispose: (db) => db.close(),
    )
    ..registerLazySingleton<SanPhamRepository>(
      () => SanPhamRepositoryImpl(
        SanPhamRemote(getIt()),
        SanPhamLocal(getIt()),
      ),
    )
    ..registerFactory(() => SanPhamCubit(getIt()));
}
