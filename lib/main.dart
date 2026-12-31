import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'c11.dart';
import 'c12.dart' show SanPhamCubit, SanPhamEntity, SanPhamRepository;
import 'c12b.dart' show DanhSachSanPham;

/// Repository trong bộ nhớ để ứng dụng mẫu chạy được khi không có máy chủ.
/// Lần làm mới thứ hai giả lập mất mạng.
class RepoBoNho implements SanPhamRepository {
  final _ra = StreamController<List<SanPhamEntity>>.broadcast();
  int _lan = 0;

  @override
  Stream<List<SanPhamEntity>> theoDoi() => _ra.stream;

  @override
  Future<KetQua<void>> lamMoi() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (++_lan == 2) return const ThatBai(MatKetNoi());
    _ra.add([
      for (var i = 1; i <= 30; i++)
        SanPhamEntity(id: i, ten: 'Sản phẩm $i', gia: i * 1000, conHang: true),
    ]);
    return const ThanhCong(null);
  }
}

void main() => runApp(
      MaterialApp(
        title: 'Cửa hàng mẫu',
        home: BlocProvider(
          create: (_) => SanPhamCubit(RepoBoNho()),
          child: Scaffold(
            appBar: AppBar(title: const Text('Cửa hàng mẫu')),
            body: const DanhSachSanPham(),
          ),
        ),
      ),
    );
