import 'package:material_ui/material_ui.dart';

int lanDungCon = 0;

class ThongTinSanPham extends StatelessWidget {
  const ThongTinSanPham({super.key});
  @override
  Widget build(BuildContext context) {
    lanDungCon++;
    return const Text('sp');
  }
}

class HieuUng extends StatefulWidget {
  const HieuUng({super.key});
  @override
  State<HieuUng> createState() => _HieuUngState();
}

class _HieuUngState extends State<HieuUng> with SingleTickerProviderStateMixin {
  late final _dieuKhien = AnimationController(vsync: this, duration: const Duration(seconds: 1))..forward();
  @override
  void dispose() {
    _dieuKhien.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
AnimatedBuilder(
  animation: _dieuKhien,
  child: const ThongTinSanPham(),        // chỉ dựng một lần
  builder: (_, child) => Transform.scale(
    scale: 1 + _dieuKhien.value * 0.05,
    child: child,
  ),
)
;
}
