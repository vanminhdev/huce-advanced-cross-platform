import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'c04.dart' show DonHang, TrangThai;

final dioProvider = Provider<Dio>((ref) => Dio());

class DonHangRepository {
  DonHangRepository(this.dio);
  final Dio dio;
  Future<List<DonHang>> danhSach() => throw UnimplementedError();
  Future<void> huy(int id) => throw UnimplementedError();
  Future<DonHang> chiTiet(int id) => throw UnimplementedError();
}

class DongDonHang extends StatelessWidget {
  const DongDonHang({super.key, required this.don});
  final DonHang don;
  @override
  Widget build(BuildContext context) => Text('don ${don.id}');
}

class ThongBaoLoi extends StatelessWidget {
  const ThongBaoLoi({super.key, required this.thuLai});
  final VoidCallback thuLai;
  @override
  Widget build(BuildContext context) => TextButton(onPressed: thuLai, child: const Text('Thử lại'));
}

class BoLoc extends Notifier<TrangThai?> {
  @override
  TrangThai? build() => null;
  void dat(TrangThai? t) => state = t;
}

final boLocProvider = NotifierProvider<BoLoc, TrangThai?>(BoLoc.new);

final donHangRepoProvider = Provider<DonHangRepository>(
  (ref) => DonHangRepository(ref.watch(dioProvider)),
);

class DanhSachDon extends AsyncNotifier<List<DonHang>> {
  @override
  Future<List<DonHang>> build() =>
      ref.watch(donHangRepoProvider).danhSach();

  Future<void> huy(int id) async {
    await ref.read(donHangRepoProvider).huy(id);
    ref.invalidateSelf();
    await future;
  }
}

final danhSachDonProvider =
    AsyncNotifierProvider<DanhSachDon, List<DonHang>>(DanhSachDon.new);

class DanhSachDonPage extends ConsumerWidget {
  const DanhSachDonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final don = ref.watch(danhSachDonProvider);
    return switch (don) {
      AsyncValue(:final value?) => ListView(
          children: [for (final d in value) DongDonHang(don: d)],
        ),
      AsyncValue(error: != null) => ThongBaoLoi(
          thuLai: () => ref.invalidate(danhSachDonProvider),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

final donLocProvider = Provider<List<DonHang>>((ref) {
  final loc = ref.watch(boLocProvider);
  final ds = ref.watch(danhSachDonProvider).value ?? const [];
  return [for (final d in ds) if (loc == null || d.trangThai == loc) d];
});

final chiTietDonProvider =
    FutureProvider.autoDispose.family<DonHang, int>(
  (ref, id) => ref.watch(donHangRepoProvider).chiTiet(id),
);
