// Bản sau khi tái cấu trúc: màn hình chỉ hiển thị và chuyển thao tác cho ViewModel.
import 'package:material_ui/material_ui.dart';

import 'don.dart';
import 'don_hang_view_model.dart';

class DonHangPage extends StatefulWidget {
  const DonHangPage({super.key, required this.service, this.gio});
  final DonService service;
  final DateTime Function()? gio;

  @override
  State<DonHangPage> createState() => _DonHangPageState();
}

class _DonHangPageState extends State<DonHangPage> {
  late final _vm = DonHangViewModel(widget.service, gio: widget.gio)..tai();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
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
    if (dongY == true) await _vm.huy(don);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => _trang(),
      );

  Widget _trang() {
    final hien = _vm.hien;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh),
            onPressed: _vm.dangTai ? null : _vm.tai,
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
                Text('Doanh thu: ${_tien(_vm.doanhThu)}'),
                Text('Tỷ lệ hủy: ${_vm.tyLeHuy}%'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Tìm theo tên khách hoặc mã đơn',
              ),
              onChanged: _vm.tim,
            ),
          ),
          Row(
            children: [
              DropdownButton<TrangThai?>(
                value: _vm.loc,
                items: [
                  const DropdownMenuItem(child: Text('Tất cả')),
                  for (final t in TrangThai.values)
                    DropdownMenuItem(value: t, child: Text(_tenTrangThai(t))),
                ],
                onChanged: _vm.datLoc,
              ),
              TextButton(
                onPressed: _vm.daoThuTu,
                child: Text(_vm.moiTruoc ? 'Mới nhất trước' : 'Cũ nhất trước'),
              ),
            ],
          ),
          if (_vm.loi case final loi?)
            Row(
              children: [
                Expanded(child: Text(loi)),
                TextButton(onPressed: _vm.tai, child: const Text('Thử lại')),
              ],
            ),
          Expanded(
            child: _vm.dangTaiLanDau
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
      trailing: _vm.huyDuoc(d)
          ? TextButton(
              onPressed: _vm.dangHuy == null ? () => _hoiHuy(d) : null,
              child: Text(_vm.dangHuy == d.id ? 'Đang hủy' : 'Hủy'),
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
