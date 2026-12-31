import 'package:flutter/foundation.dart';

import 'c01.dart';

abstract interface class SanPhamRepository {
  Future<KetQua<SanPham>> chiTiet(int id);
}

class ChiTietViewModel extends ChangeNotifier {
  ChiTietViewModel(this._repo, this.id);
  final SanPhamRepository _repo;
  final int id;

  SanPham? _sanPham;
  String? _loi;
  bool _dangTai = false;
  bool _daHuy = false;

  SanPham? get sanPham => _sanPham;
  String? get loi => _loi;
  bool get dangTai => _dangTai;

  Future<void> tai() async {
    if (_dangTai) return;
    _dangTai = true;
    _loi = null;
    notifyListeners();
    switch (await _repo.chiTiet(id)) {
      case ThanhCong(:final duLieu): _sanPham = duLieu;
      case ThatBai(:final thongBao): _loi = thongBao;
    }
    _dangTai = false;
    if (!_daHuy) notifyListeners();
  }

  @override
  void dispose() {
    _daHuy = true;
    super.dispose();
  }
}
