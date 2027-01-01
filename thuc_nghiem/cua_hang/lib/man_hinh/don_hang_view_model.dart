import 'package:flutter/foundation.dart';

import 'don.dart';

class DonHangViewModel extends ChangeNotifier {
  DonHangViewModel(this._service, {DateTime Function()? gio})
      : _gio = gio ?? DateTime.now;
  final DonService _service;
  final DateTime Function() _gio;

  List<Don> _tatCa = [];
  String _tuKhoa = '';
  TrangThai? _loc;
  bool _moiTruoc = true;
  bool _dangTai = false;
  int? _dangHuy;
  String? _loi;
  bool _daDong = false;

  TrangThai? get loc => _loc;
  bool get moiTruoc => _moiTruoc;
  bool get dangTai => _dangTai;
  bool get dangTaiLanDau => _dangTai && _tatCa.isEmpty;
  int? get dangHuy => _dangHuy;
  String? get loi => _loi;

  int get doanhThu => _tatCa
      .where((d) => d.trangThai == TrangThai.daGiao)
      .fold(0, (t, d) => t + d.tong);

  int get tyLeHuy => _tatCa.isEmpty
      ? 0
      : (_tatCa.where((d) => d.trangThai == TrangThai.daHuy).length *
              100 /
              _tatCa.length)
          .round();

  List<Don> get hien => _tatCa.where((d) {
        if (_loc != null && d.trangThai != _loc) return false;
        if (_tuKhoa.isEmpty) return true;
        return d.khach.toLowerCase().contains(_tuKhoa) || '${d.id}' == _tuKhoa;
      }).toList()
        ..sort((a, b) => _moiTruoc
            ? b.taoLuc.compareTo(a.taoLuc)
            : a.taoLuc.compareTo(b.taoLuc));

  bool huyDuoc(Don d) =>
      d.trangThai == TrangThai.moi &&
      _gio().difference(d.taoLuc) <= const Duration(hours: 24);

  void tim(String s) {
    _tuKhoa = s.trim().toLowerCase();
    _bao();
  }

  void datLoc(TrangThai? t) {
    _loc = t;
    _bao();
  }

  void daoThuTu() {
    _moiTruoc = !_moiTruoc;
    _bao();
  }

  Future<void> tai() async {
    if (_dangTai) return;
    _dangTai = true;
    _loi = null;
    _bao();
    try {
      _tatCa = await _service.danhSach();
    } catch (_) {
      _loi = 'Không tải được đơn hàng';
    }
    _dangTai = false;
    _bao();
  }

  Future<void> huy(Don don) async {
    if (_dangHuy != null) return;
    _dangHuy = don.id;
    _loi = null;
    _bao();
    try {
      await _service.huy(don.id);
      _tatCa = [
        for (final d in _tatCa)
          if (d.id == don.id) d.doiTrangThai(TrangThai.daHuy) else d,
      ];
    } catch (_) {
      _loi = 'Không hủy được đơn ${don.id}';
    }
    _dangHuy = null;
    _bao();
  }

  void _bao() {
    if (!_daDong) notifyListeners();
  }

  @override
  void dispose() {
    _daDong = true;
    super.dispose();
  }
}
