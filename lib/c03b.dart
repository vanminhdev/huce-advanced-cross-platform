import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class Dem extends StatefulWidget {
  const Dem({super.key});
  @override
  State<Dem> createState() => _DemState();
}
class _DemState extends State<Dem> {
  int n = 0;
  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: () => setState(() => n++), child: Text('dem $n'));
}
class DonPage extends StatelessWidget {
  const DonPage({super.key});
  @override
  Widget build(BuildContext context) => const Text('trang don');
}

class DanhSachVuot extends StatefulWidget {
  const DanhSachVuot({super.key, required this.banDau});
  final List<String> banDau;

  @override
  State<DanhSachVuot> createState() => _DanhSachVuotState();
}

class _DanhSachVuotState extends State<DanhSachVuot> {
  late final _ds = [...widget.banDau];

  void _xoa(int i) {
    final muc = _ds[i];
    setState(() => _ds.removeAt(i));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Đã xóa $muc'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () {
            if (mounted) setState(() => _ds.insert(i, muc));
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
        itemCount: _ds.length,
        itemBuilder: (_, i) => Dismissible(
          key: ValueKey(_ds[i]),
          onDismissed: (_) => _xoa(i),
          child: ListTile(title: Text(_ds[i])),
        ),
      );
}

String? kiemTraEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Nhập email';
  final hopLe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
  return hopLe ? null : 'Email không đúng định dạng';
}

Widget oEmail(TextEditingController dk) => TextFormField(
      controller: dk,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: kiemTraEmail,
    );

class ChanThoat extends StatelessWidget {
  const ChanThoat({super.key, required this.coThayDoi, required this.child});
  final bool coThayDoi;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: !coThayDoi,
        onPopInvokedWithResult: (daThoat, _) async {
          if (daThoat) return;
          final dongY = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Bỏ thay đổi?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Ở lại'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Bỏ'),
                ),
              ],
            ),
          );
          if (dongY == true && context.mounted) Navigator.pop(context);
        },
        child: child,
      );
}

Future<void> chonMau(BuildContext context) async {
  final mau = await Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => const ChonMauPage()),
  );
  if (mau == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Đã chọn $mau')));
}

class ChonMauPage extends StatelessWidget {
  const ChonMauPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Chọn màu')),
        body: ListView(children: [
          for (final m in const ['Đỏ', 'Xanh'])
            ListTile(
              title: Text(m),
              onTap: () => Navigator.pop(context, m),
            ),
        ]),
      );
}

final routerTheo3The = GoRouter(
  initialLocation: '/trang-chu',
  errorBuilder: (_, state) => Text('Không có trang ${state.uri.path}'),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, vo) => Scaffold(
        body: vo,
        bottomNavigationBar: NavigationBar(
          selectedIndex: vo.currentIndex,
          onDestinationSelected: (i) => vo.goBranch(
            i,
            initialLocation: i == vo.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home), label: 'Trang chủ'),
            NavigationDestination(
              icon: Icon(Icons.receipt), label: 'Đơn hàng'),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/trang-chu', builder: (_, _) => const Dem()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/don-hang', builder: (_, _) => const DonPage()),
        ]),
      ],
    ),
  ],
);
