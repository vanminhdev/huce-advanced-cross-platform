import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' show expect;
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'c04.dart' show DonHang;
import 'c08.dart' show danhSachDonProvider, donHangRepoProvider;

part 'c08b.g.dart';

class LoiNghiepVu implements Exception {}
abstract interface class Kho {
  Future<int> soLuong(int id);
}
class KhoGia implements Kho {
  KhoGia(this.sl);
  final Map<int, int> sl;
  int goi = 0;
  @override
  Future<int> soLuong(int id) async {
    goi++;
    return sl[id] ?? (throw LoiNghiepVu());
  }
}
final khoProvider = Provider<Kho>((ref) => throw UnimplementedError());
abstract interface class YeuThichApi {
  Future<Set<int>> tai();
  Future<void> luu(Set<int> ds);
}
final yeuThichApiProvider = Provider<YeuThichApi>((ref) => throw UnimplementedError());
final yeuThichProvider = AsyncNotifierProvider<YeuThich, Set<int>>(YeuThich.new);

@immutable
class BoLocDon {
  const BoLocDon({this.tuKhoa = '', this.chiChuaGiao = false});
  final String tuKhoa;
  final bool chiChuaGiao;

  BoLocDon copyWith({String? tuKhoa, bool? chiChuaGiao}) => BoLocDon(
        tuKhoa: tuKhoa ?? this.tuKhoa,
        chiChuaGiao: chiChuaGiao ?? this.chiChuaGiao,
      );
}

class BoLocDonNotifier extends Notifier<BoLocDon> {
  @override
  BoLocDon build() => const BoLocDon();

  void datTuKhoa(String s) => state = state.copyWith(tuKhoa: s.trim());
  void doiChuaGiao() =>
      state = state.copyWith(chiChuaGiao: !state.chiChuaGiao);
}

final boLocDonProvider =
    NotifierProvider<BoLocDonNotifier, BoLocDon>(BoLocDonNotifier.new);

@riverpod
Future<int> tonKho(Ref ref, int sanPhamId) async {
  final kho = ref.watch(khoProvider);
  return kho.soLuong(sanPhamId);
}

@riverpod
class DemLuot extends _$DemLuot {
  @override
  int build() => 0;

  void tang() => state++;
}

class ThanhLoc extends ConsumerWidget {
  const ThanhLoc({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(danhSachDonProvider, (cu, moi) {
      if (moi.hasError && !moi.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không cập nhật được')),
        );
      }
    });
    final chua = ref.watch(
      boLocDonProvider.select((b) => b.chiChuaGiao),
    );
    return FilterChip(
      label: const Text('Chưa giao'),
      selected: chua,
      onSelected: (_) =>
          ref.read(boLocDonProvider.notifier).doiChuaGiao(),
    );
  }
}

class YeuThich extends AsyncNotifier<Set<int>> {
  @override
  Future<Set<int>> build() => ref.watch(yeuThichApiProvider).tai();

  Future<bool> doi(int id) async {
    final cu = await future;
    final moi = cu.contains(id) ? ({...cu}..remove(id)) : {...cu, id};
    state = AsyncData(moi);
    final kq = await AsyncValue.guard(
      () => ref.read(yeuThichApiProvider).luu(moi),
    );
    if (!ref.mounted) return false;
    if (kq.hasError) state = AsyncData(cu);
    return !kq.hasError;
  }
}

final chiTietLuuDemProvider =
    FutureProvider.autoDispose.family<DonHang, int>((ref, id) async {
  final don = await ref.watch(donHangRepoProvider).chiTiet(id);
  final giu = ref.keepAlive();
  final hen = Timer(const Duration(minutes: 5), giu.close);
  ref.onDispose(hen.cancel);
  return don;
});

Duration? chinhSachThuLai(int lan, Object loi) {
  if (lan >= 3) return null;
  if (loi is LoiNghiepVu) return null;
  return Duration(milliseconds: 200 * (1 << lan));
}

final khoProviderCoThuLai = FutureProvider<int>(
  (ref) => ref.watch(khoProvider).soLuong(1),
  retry: chinhSachThuLai,
);

Future<void> kiemThuTonKho() async {
  final c = ProviderContainer.test(overrides: [
    khoProvider.overrideWithValue(KhoGia({7: 12})),
  ]);

  expect(await c.read(tonKhoProvider(7).future), 12);

  c.read(demLuotProvider.notifier).tang();
  await c.pump();
  expect(c.read(demLuotProvider), 0);   // đã tự hủy vì không ai theo dõi
}
