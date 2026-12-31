import 'package:flutter_riverpod/flutter_riverpod.dart';

class TuKhoa extends Notifier<String> {
  @override
  String build() => '';
  void dat(String tu) => state = tu;
}

final tuKhoaProvider = NotifierProvider<TuKhoa, String>(TuKhoa.new);

final soKyTuProvider = Provider<int>(
  (ref) => ref.read(tuKhoaProvider).length,
);

class LichSu extends Notifier<List<String>> {
  @override
  List<String> build() => [];
  void them(String tu) => state.add(tu);
}

final lichSuProvider =
    NotifierProvider<LichSu, List<String>>(LichSu.new);
