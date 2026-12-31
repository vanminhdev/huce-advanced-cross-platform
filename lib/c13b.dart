import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'c06.dart' show CoSoDuLieu;
import 'c12.dart';
import 'c13.dart' show CauHinh, taoDio, moKetNoi;

class GioCuaToi {
  GioCuaToi(this.chu);
  final String chu;
  bool daDong = false;
  void dong() => daDong = true;
}
class CauHinhXa {
  static Future<CauHinhXa> tai() async => CauHinhXa();
}
class DichVuGia {
  DichVuGia(this.c);
  final CauHinhXa c;
}

class LapRap {
  LapRap(this.cauHinh);
  final CauHinh cauHinh;

  late final Dio dio = taoDio(cauHinh.diaChiApi);
  late final CoSoDuLieu csdl = CoSoDuLieu(moKetNoi());
  late final SanPhamRepository sanPham = SanPhamRepositoryImpl(
    SanPhamRemote(dio),
    SanPhamLocal(csdl),
  );

  SanPhamCubit sanPhamCubit() => SanPhamCubit(sanPham);

  Future<void> dong() => csdl.close();
}

Future<void> batDauPhien(GetIt g, String nguoiDung) async {
  g.pushNewScope(
    scopeName: 'phien',
    init: (g) => g.registerLazySingleton<GioCuaToi>(
      () => GioCuaToi(nguoiDung),
      dispose: (gio) => gio.dong(),
    ),
  );
}

Future<void> ketThucPhien(GetIt g) => g.dropScope('phien');

Future<void> khoiDong(GetIt g) async {
  g
    ..registerSingletonAsync<CauHinhXa>(CauHinhXa.tai)
    ..registerSingletonWithDependencies<DichVuGia>(
      () => DichVuGia(g<CauHinhXa>()),
      dependsOn: [CauHinhXa],
    );
  await g.allReady(timeout: const Duration(seconds: 5));
}
