import 'package:bloc/bloc.dart';
import 'package:get_it/get_it.dart';

class Phien {
  String? token;
}
class DonHangApi {
  DonHangApi(this.phien);
  final Phien phien;
}
class BoDemCubit extends Cubit<int> {
  BoDemCubit() : super(0);
  void tang() => emit(state + 1);
}

void dangKy(GetIt g) {
  g
    ..registerSingleton<DonHangApi>(DonHangApi(g<Phien>()))
    ..registerLazySingleton<Phien>(Phien.new)
    ..registerLazySingleton<BoDemCubit>(BoDemCubit.new);
}

void dangXuat(GetIt g) {
  g<Phien>().token = null;
}
