import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'c13_inj.config.dart';

final getIt = GetIt.asNewInstance();

abstract interface class SanPhamRepository {}

@injectable
class SanPhamRemote {}

@injectable
class SanPhamLocal {}

@LazySingleton(as: SanPhamRepository)
class SanPhamRepositoryImpl implements SanPhamRepository {
  SanPhamRepositoryImpl(this._xa, this._cucBo);
  final SanPhamRemote _xa;
  final SanPhamLocal _cucBo;
  // ...
}

@InjectableInit()
void cauHinhPhuThuoc(String moiTruong) =>
    getIt.init(environment: moiTruong);

abstract interface class ThanhToanApi {
  String get ten;
}

@Environment('dev')
@LazySingleton(as: ThanhToanApi)
class ThanhToanGia implements ThanhToanApi {
  @override
  String get ten => 'giả';
}

@Environment('prod')
@LazySingleton(as: ThanhToanApi)
class ThanhToanThat implements ThanhToanApi {
  ThanhToanThat(this.dio);
  final Dio dio;
  @override
  String get ten => 'thật';
}

@module
abstract class ThuVienNgoai {
  @lazySingleton
  Dio get dio => Dio();
}
