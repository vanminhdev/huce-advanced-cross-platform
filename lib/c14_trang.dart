import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'c11.dart';
import 'c12.dart';

class SanPhamPage extends StatelessWidget {
  const SanPhamPage({super.key, required this.repo});
  final SanPhamRepository repo;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SanPhamCubit(repo),
    child: Scaffold(
      body: BlocBuilder<SanPhamCubit, SanPhamState>(
        builder: (context, s) => Column(children: [
          if (s.dangTai) const CircularProgressIndicator(),
          if (s.loi is MatKetNoi) const Text('Mất kết nối'),
          for (final d in s.ds) Text(d.ten),
          FilledButton(onPressed: context.read<SanPhamCubit>().lamMoi, child: const Text('Thử lại')),
        ]),
      ),
    ),
  );
}
