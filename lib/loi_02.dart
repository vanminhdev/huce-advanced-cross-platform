import 'dart:async';

import 'package:material_ui/material_ui.dart';

class NhanGia extends StatefulWidget {
  const NhanGia({super.key, required this.gia});
  final int gia;

  @override
  State<NhanGia> createState() => _NhanGiaState();
}

class _NhanGiaState extends State<NhanGia> {
  late String _chu;
  bool _sang = false;

  @override
  void initState() {
    super.initState();
    _chu = '${widget.gia} đ';
    Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _sang = !_sang);
    });
  }

  @override
  Widget build(BuildContext context) =>
      Opacity(opacity: _sang ? 1 : 0.6, child: Text(_chu));
}
