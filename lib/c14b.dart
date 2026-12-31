import 'dart:async';

class TimKiemTre {
  TimKiemTre(this._tim, {this.cho = const Duration(milliseconds: 300)});
  final void Function(String) _tim;
  final Duration cho;
  Timer? _hen;

  void go(String tu) {
    _hen?.cancel();
    _hen = Timer(cho, () => _tim(tu));
  }

  void dong() => _hen?.cancel();
}

int phiGiao(int tongTien) => tongTien > 500000 ? 0 : 30000;
