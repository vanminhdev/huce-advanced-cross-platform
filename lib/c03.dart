import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class BieuMau extends StatefulWidget {
  const BieuMau({super.key, required this.dangKy});
  final Future<void> Function(String) dangKy;
  @override
  State<BieuMau> createState() => _BieuMauState();
}

class _BieuMauState extends State<BieuMau> {
  bool _dangGui = false;
final _khoa = GlobalKey<FormState>();
final _email = TextEditingController();

@override
void dispose() {
  _email.dispose();
  super.dispose();
}

Future<void> _gui() async {
  if (!_khoa.currentState!.validate()) return;
  setState(() => _dangGui = true);
  try {
    await widget.dangKy(_email.text.trim());
    if (!mounted) return;
    context.go('/trang-chu');
  } finally {
    if (mounted) setState(() => _dangGui = false);
  }
}
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Form(
      key: _khoa,
      child: Column(children: [
        TextFormField(controller: _email, validator: (v) => (v ?? '').contains('@') ? null : 'Sai'),
        FilledButton(onPressed: _dangGui ? null : _gui, child: const Text('Gửi')),
      ]),
    ),
  );
}

class Phien extends ChangeNotifier {
  bool daDangNhap = false;
  void dat(bool v) {
    daDangNhap = v;
    notifyListeners();
  }
}

final phien = Phien();

class DangNhapPage extends StatelessWidget {
  const DangNhapPage({super.key});
  @override
  Widget build(BuildContext context) => const Text('dang-nhap');
}

class DanhSachPage extends StatelessWidget {
  const DanhSachPage({super.key});
  @override
  Widget build(BuildContext context) => const Text('danh-sach');
}

class ChiTietPage extends StatelessWidget {
  const ChiTietPage({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => Text('chi-tiet $id');
}

final router = GoRouter(
  initialLocation: '/san-pham',
  refreshListenable: phien,
  redirect: (context, state) {
    final daVao = phien.daDangNhap;
    final oTrangVao = state.matchedLocation == '/dang-nhap';
    if (!daVao && !oTrangVao) {
      return '/dang-nhap?tu=${Uri.encodeComponent(state.uri.toString())}';
    }
    if (daVao && oTrangVao) {
      final tu = state.uri.queryParameters['tu'] ?? '';
      final noiBo = tu.startsWith('/') &&
          !tu.startsWith('//') &&
          !tu.contains(r'\');
      return noiBo ? tu : '/san-pham';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/dang-nhap', builder: (_, _) => const DangNhapPage()),
    GoRoute(
      path: '/san-pham',
      builder: (_, _) => const DanhSachPage(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (_, s) =>
              ChiTietPage(id: int.tryParse(s.pathParameters['id']!) ?? 0),
        ),
      ],
    ),
  ],
);
