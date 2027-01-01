import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mien/mien.dart';

import 'cubit.dart';

class DanhSachPage extends StatelessWidget {
  const DanhSachPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Sản phẩm'),
          actions: [
            IconButton(
              tooltip: 'Giỏ hàng',
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => context.push('/gio'),
            ),
          ],
        ),
        body: BlocBuilder<SanPhamCubit, SanPhamState>(
          builder: (context, s) => Column(children: [
            if (s.dangTai) const Text('Đang tải'),
            if (s.loi case final loi?) ...[
              Text(thongBao(loi)),
              TextButton(
                onPressed: context.read<SanPhamCubit>().lamMoi,
                child: const Text('Thử lại'),
              ),
            ],
            for (final sp in s.ds)
              ListTile(
                title: Text(sp.ten),
                subtitle: Text(sp.conHang ? '${sp.gia} đ' : 'Hết hàng'),
                trailing: IconButton(
                  tooltip: 'Thêm ${sp.ten}',
                  icon: const Icon(Icons.add),
                  onPressed: sp.conHang
                      ? () => context.read<GioCubit>().them(sp)
                      : null,
                ),
              ),
          ]),
        ),
      );
}

class GioPage extends StatefulWidget {
  const GioPage({super.key});
  @override
  State<GioPage> createState() => _GioPageState();
}

class _GioPageState extends State<GioPage> {
  final _tinh = TextEditingController();

  @override
  void dispose() {
    _tinh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Giỏ hàng')),
        body: BlocConsumer<GioCubit, GioState>(
          listenWhen: (truoc, sau) => truoc.don != sau.don && sau.don != null,
          listener: (context, s) => context.go('/xong/${s.don!.id}'),
          builder: (context, s) => Column(children: [
            for (final d in s.gio.dong)
              ListTile(
                title: Text('${d.sanPham.ten} x ${d.soLuong}'),
                leading: IconButton(
                  tooltip: 'Bớt ${d.sanPham.ten}',
                  icon: const Icon(Icons.remove),
                  onPressed: () =>
                      context.read<GioCubit>().bot(d.sanPham.id),
                ),
                trailing: IconButton(
                  tooltip: 'Thêm ${d.sanPham.ten}',
                  icon: const Icon(Icons.add),
                  onPressed: () => context.read<GioCubit>().them(d.sanPham),
                ),
              ),
            Text('Phí giao: ${s.gio.phiGiao} đ'),
            Text('Tổng: ${s.gio.tong} đ'),
            if (s.loi case final loi?) Text(thongBao(loi)),
            TextField(
              controller: _tinh,
              decoration: const InputDecoration(labelText: 'Tỉnh'),
            ),
            FilledButton(
              onPressed: s.dangGui
                  ? null
                  : () => context.read<GioCubit>().dat(_tinh.text),
              child: const Text('Đặt hàng'),
            ),
          ]),
        ),
      );
}

class XongPage extends StatelessWidget {
  const XongPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Text('Đã đặt đơn số $id'),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Về danh sách'),
          ),
        ]),
      );
}

GoRouter taoRouter() => GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const DanhSachPage()),
      GoRoute(path: '/gio', builder: (_, _) => const GioPage()),
      GoRoute(
        path: '/xong/:id',
        builder: (_, s) => XongPage(id: s.pathParameters['id']!),
      ),
    ]);
