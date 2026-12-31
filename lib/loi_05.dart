import 'dart:async';

class TimKiem {
  TimKiem(this._goi);
  final Future<List<String>> Function(String) _goi;
  final _ra = StreamController<List<String>>();

  Stream<List<String>> get ketQua => _ra.stream;

  Future<void> go(String tu) async {
    _ra.add(await _goi(tu));
  }

  Future<void> luuTatCa(
    List<String> ds,
    Future<void> Function(String) luu,
  ) async {
    ds.forEach((tu) async => await luu(tu));
  }
}
