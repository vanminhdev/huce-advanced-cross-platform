import 'package:bloc/bloc.dart';

class DonHangCubit extends Cubit<List<int>> {
  DonHangCubit(Stream<List<int>> nguon, this._tai) : super([]) {
    nguon.listen(emit);
  }
  final Future<List<int>> Function() _tai;

  void them(int id) {
    state.add(id);
    emit(state);
  }

  Future<void> taiLai() async {
    final ds = await _tai();
    emit(ds);
  }
}
