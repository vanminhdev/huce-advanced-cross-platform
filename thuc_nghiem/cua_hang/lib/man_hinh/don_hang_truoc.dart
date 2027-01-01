// Bản trước khi tái cấu trúc: tải dữ liệu, lọc, sắp xếp, thống kê và quy tắc hủy
// đều nằm trong State của màn hình.
import 'package:material_ui/material_ui.dart';

import 'don.dart';

class DonHangPage extends StatefulWidget {
  const DonHangPage({super.key, required this.service, this.gio});
  final DonService service;
  final DateTime Function()? gio;

  @override
  State<DonHangPage> createState() => _DonHangPageState();
}

class _DonHangPageState extends State<DonHangPage> {
  final _tuKhoa = TextEditingController();
  List<Don> _tatCa = [];
  TrangThai? _loc;
  bool _moiTruoc = true;
  bool _dangTai = false;
  int? _dangHuy;
  String? _loi;

  @override
  void initState() {
    super.initState();
    _tai();
  }

  @override
  void dispose() {
    _tuKhoa.dispose();
    super.dispose();
  }

  Future<void> _tai() async {
    if (_dangTai) return;
    setState(() {
      _dangTai = true;
      _loi = null;
    });
    try {
      final ds = await widget.service.danhSach();
      if (!mounted) return;
      setState(() => _tatCa = ds);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loi = 'Không tải được đơn hàng');
    } finally {
      if (mounted) setState(() => _dangTai = false);
    }
  }

  Future<void> _huy(Don don) async {
    if (_dangHuy != null) return;
    setState(() {
      _dangHuy = don.id;
      _loi = null;
    });
    try {
      await widget.service.huy(don.id);
      if (!mounted) return;
      setState(() {
        _tatCa = [
          for (final d in _tatCa)
            if (d.id == don.id) d.doiTrangThai(TrangThai.daHuy) else d,
        ];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loi = 'Không hủy được đơn ${don.id}');
    } finally {
      if (mounted) setState(() => _dangHuy = null);
    }
  }

  Future<void> _hoiHuy(Don don) async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hủy đơn ${don.id}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đồng ý'),
          ),
        ],
      ),
    );
    if (dongY == true) await _huy(don);
  }

  @override
  Widget build(BuildContext context) {
    final tu = _tuKhoa.text.trim().toLowerCase();
    final hien = _tatCa.where((d) {
      if (_loc != null && d.trangThai != _loc) return false;
      if (tu.isEmpty) return true;
      return d.khach.toLowerCase().contains(tu) || '${d.id}' == tu;
    }).toList()
      ..sort((a, b) => _moiTruoc
          ? b.taoLuc.compareTo(a.taoLuc)
          : a.taoLuc.compareTo(b.taoLuc));

    var doanhThu = 0;
    var soHuy = 0;
    for (final d in _tatCa) {
      if (d.trangThai == TrangThai.daGiao) doanhThu += d.tong;
      if (d.trangThai == TrangThai.daHuy) soHuy++;
    }
    final tyLeHuy = _tatCa.isEmpty ? 0 : (soHuy * 100 / _tatCa.length).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh),
            onPressed: _dangTai ? null : _tai,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Doanh thu: ${_tien(doanhThu)}'),
                Text('Tỷ lệ hủy: $tyLeHuy%'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextField(
              controller: _tuKhoa,
              decoration: const InputDecoration(
                labelText: 'Tìm theo tên khách hoặc mã đơn',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Row(
            children: [
              DropdownButton<TrangThai?>(
                value: _loc,
                items: [
                  const DropdownMenuItem(child: Text('Tất cả')),
                  for (final t in TrangThai.values)
                    DropdownMenuItem(value: t, child: Text(_tenTrangThai(t))),
                ],
                onChanged: (t) => setState(() => _loc = t),
              ),
              TextButton(
                onPressed: () => setState(() => _moiTruoc = !_moiTruoc),
                child: Text(_moiTruoc ? 'Mới nhất trước' : 'Cũ nhất trước'),
              ),
            ],
          ),
          if (_loi != null)
            Row(
              children: [
                Expanded(child: Text(_loi!)),
                TextButton(onPressed: _tai, child: const Text('Thử lại')),
              ],
            ),
          Expanded(
            child: _dangTai && _tatCa.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : hien.isEmpty
                    ? const Center(child: Text('Không có đơn phù hợp'))
                    : ListView.builder(
                        itemCount: hien.length,
                        itemBuilder: (context, i) => _dong(hien[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _dong(Don d) {
    final gio = (widget.gio ?? DateTime.now)();
    final conHan = gio.difference(d.taoLuc) <= const Duration(hours: 24);
    final huyDuoc = d.trangThai == TrangThai.moi && conHan;
    final Color mau;
    switch (d.trangThai) {
      case TrangThai.moi:
        mau = Colors.blue;
      case TrangThai.dangGiao:
        mau = Colors.orange;
      case TrangThai.daGiao:
        mau = Colors.green;
      case TrangThai.daHuy:
        mau = Colors.red;
    }
    return ListTile(
      leading: Icon(Icons.circle, color: mau, size: 12),
      title: Text('${d.id} - ${d.khach}'),
      subtitle: Text('${_tien(d.tong)}, ${_tenTrangThai(d.trangThai)}'),
      trailing: huyDuoc
          ? TextButton(
              onPressed: _dangHuy == null ? () => _hoiHuy(d) : null,
              child: Text(_dangHuy == d.id ? 'Đang hủy' : 'Hủy'),
            )
          : null,
    );
  }

  String _tenTrangThai(TrangThai t) {
    switch (t) {
      case TrangThai.moi:
        return 'Mới';
      case TrangThai.dangGiao:
        return 'Đang giao';
      case TrangThai.daGiao:
        return 'Đã giao';
      case TrangThai.daHuy:
        return 'Đã hủy';
    }
  }

  String _tien(int so) {
    final s = '$so';
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return '$b đ';
  }
}
