import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'c01.dart';

class Don {
  const Don(this.id, this.taoLuc, {this.daHuy = false});
  final int id;
  final DateTime taoLuc;
  final bool daHuy;
  Don copyWith({bool? daHuy}) => Don(id, taoLuc, daHuy: daHuy ?? this.daHuy);
}
abstract interface class DonRepository {
  Future<KetQua<void>> huy(int id);
  Future<bool> daHuy(int id);
}
final donRepoProvider = Provider<DonRepository>((ref) => throw UnimplementedError());

class NutHuyDon extends StatefulWidget {
  const NutHuyDon({super.key, required this.don, required this.dio});
  final Map<String, dynamic> don;
  final Dio dio;

  @override
  State<NutHuyDon> createState() => _NutHuyDonState();
}

class _NutHuyDonState extends State<NutHuyDon> {
  @override
  Widget build(BuildContext context) {
    final tuoi = DateTime.now()
        .difference(DateTime.parse(widget.don['tao_luc'] as String));
    final huyDuoc =
        widget.don['trang_thai'] == 'moi' && tuoi.inHours < 24;
    return FilledButton(
      onPressed: !huyDuoc
          ? null
          : () async {
              final id = widget.don['id'];
              await widget.dio.post<void>('/don-hang/$id/huy');
              setState(() => widget.don['trang_thai'] = 'da_huy');
            },
      child: const Text('Hủy đơn'),
    );
  }
}

abstract interface class HuyDonView {
  void hienDangXuLy(bool dang);
  void hienDaHuy();
  void hienLoi(String thongBao);
}

class HuyDonPresenter {
  HuyDonPresenter(this._view, this._huy);
  final HuyDonView _view;
  final Future<KetQua<void>> Function(int id) _huy;

  Future<void> khiBamHuy(int id) async {
    _view.hienDangXuLy(true);
    final kq = await _huy(id);
    _view.hienDangXuLy(false);
    switch (kq) {
      case ThanhCong():
        _view.hienDaHuy();
      case ThatBai(:final thongBao):
        _view.hienLoi(thongBao);
    }
  }
}

mixin GiaiPhongAnToan on ChangeNotifier {
  bool _daGiaiPhong = false;

  @override
  void notifyListeners() {
    if (!_daGiaiPhong) super.notifyListeners();
  }

  @override
  void dispose() {
    _daGiaiPhong = true;
    super.dispose();
  }
}

class Lenh<T> extends ChangeNotifier with GiaiPhongAnToan {
  Lenh(this._viec);
  final Future<KetQua<T>> Function() _viec;

  bool _dangChay = false;
  KetQua<T>? _ketQua;

  bool get dangChay => _dangChay;
  KetQua<T>? get ketQua => _ketQua;

  Future<void> chay() async {
    if (_dangChay) return;
    _dangChay = true;
    _ketQua = null;
    notifyListeners();
    try {
      _ketQua = await _viec();
    } finally {
      _dangChay = false;
      notifyListeners();
    }
  }
}

class HuyDonViewModel extends ChangeNotifier with GiaiPhongAnToan {
  HuyDonViewModel(this._repo, this._don, {DateTime Function()? gio})
      : _gio = gio ?? DateTime.now {
    huy = Lenh(_huy);
  }
  final DonRepository _repo;
  final DateTime Function() _gio;
  Don _don;
  late final Lenh<void> huy;

  bool get daHuy => _don.daHuy;
  bool get huyDuoc =>
      !_don.daHuy && _gio().difference(_don.taoLuc).inHours < 24;

  Future<KetQua<void>> _huy() async {
    final kq = await _repo.huy(_don.id);
    if (kq is ThanhCong) {
      _don = _don.copyWith(daHuy: true);
      notifyListeners();
    }
    return kq;
  }

  @override
  void dispose() {
    huy.dispose();
    super.dispose();
  }
}

class NutHuyDonMoi extends StatelessWidget {
  const NutHuyDonMoi({super.key, required this.vm});
  final HuyDonViewModel vm;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([vm, vm.huy]),
        builder: (_, _) => Column(children: [
          FilledButton(
            onPressed:
                vm.huyDuoc && !vm.huy.dangChay ? vm.huy.chay : null,
            child: Text(vm.daHuy ? 'Đã hủy' : 'Hủy đơn'),
          ),
          if (vm.huy.ketQua case ThatBai(:final thongBao)) Text(thongBao),
        ]),
      );
}

class HuyDonNotifier extends AsyncNotifier<bool> {
  HuyDonNotifier(this.id);
  final int id;

  @override
  Future<bool> build() => ref.watch(donRepoProvider).daHuy(id);

  Future<void> huy() async {
    if (state.isLoading) return;
    state = const AsyncLoading<bool>();
    state = switch (await ref.read(donRepoProvider).huy(id)) {
      ThanhCong() => const AsyncData(true),
      ThatBai(:final thongBao) =>
        AsyncError(thongBao, StackTrace.current),
    };
  }
}

final huyDonProvider =
    AsyncNotifierProvider.family<HuyDonNotifier, bool, int>(
  HuyDonNotifier.new,
);
