import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mien/mien.dart';

import 'du_lieu/repository.dart';
import 'du_lieu/san_pham_cuc_bo.dart';
import 'du_lieu/san_pham_xa.dart';
import 'trinh_bay/cubit.dart';
import 'trinh_bay/trang.dart';

/// Nối ba tầng. Kiểm thử truyền Dio với máy chủ giả và bộ lưu trong bộ nhớ.
class UngDung extends StatefulWidget {
  const UngDung({super.key, required this.dio, required this.cucBo});
  final Dio dio;
  final SanPhamCucBo cucBo;

  @override
  State<UngDung> createState() => _UngDungState();
}

class _UngDungState extends State<UngDung> {
  final GoRouter _router = taoRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SanPhamCubit(
              SanPhamRepositoryImpl(SanPhamXa(widget.dio), widget.cucBo),
            ),
          ),
          BlocProvider(
            create: (_) => GioCubit(DatHang(DonHangRepositoryImpl(widget.dio))),
          ),
        ],
        child: MaterialApp.router(routerConfig: _router),
      );
}
