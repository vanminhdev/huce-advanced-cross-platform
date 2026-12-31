import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/drift.dart' as d;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'c06.dart';
import 'c11.dart';
import 'c12.dart' show SanPhamCubit, SanPhamState;

class SanPhamModel {
  const SanPhamModel(this.id, this.ten, this.gia);
  factory SanPhamModel.fromJson(Map<String, dynamic> j) =>
      SanPhamModel(j['id'] as int, j['ten'] as String, j['gia'] as int);
  final int id, gia;
  final String ten;
}

extension on d.GeneratedColumn<DateTime> {
  d.Expression<DateTime> max() => d.DateTimeAggregate(this).max();
}

class SanPhamXa {
  SanPhamXa(this._dio);
  final Dio _dio;

  Future<List<SanPhamModel>> danhSach() async {
    final r = await _dio.get<List<dynamic>>('/san-pham');
    return [
      for (final j in r.data ?? const [])
        SanPhamModel.fromJson(j as Map<String, dynamic>),
    ];
  }
}

class SanPhamCucBo {
  SanPhamCucBo(this._db);
  final CoSoDuLieu _db;

  Stream<List<SanPham>> theoDoi() => _db.theoDoi('');

  Future<void> thayTatCa(List<SanPhamModel> ds, DateTime luc) =>
      _db.transaction(() async {
        await _db.delete(_db.sanPhams).go();
        await _db.luuTatCa([
          for (final m in ds)
            SanPhamsCompanion.insert(
              id: Value(m.id),
              ten: m.ten,
              gia: m.gia,
              capNhatLuc: luc,
            ),
        ]);
      });

  Future<DateTime?> lanCapNhatCuoi() async {
    final lonNhat = _db.sanPhams.capNhatLuc.max();
    final q = _db.selectOnly(_db.sanPhams)..addColumns([lonNhat]);
    return (await q.getSingle()).read(lonNhat);
  }
}

class SanPhamRepo {
  SanPhamRepo(this._xa, this._cucBo, {DateTime Function()? gio})
      : _gio = gio ?? DateTime.now;
  final SanPhamXa _xa;
  final SanPhamCucBo _cucBo;
  final DateTime Function() _gio;
  Future<KetQua<void>>? _dangLam;

  static const hanDung = Duration(minutes: 10);

  Stream<List<SanPham>> theoDoi() => _cucBo.theoDoi();

  Future<KetQua<void>> lamMoiNeuCu() async {
    final cuoi = await _cucBo.lanCapNhatCuoi();
    final conMoi = cuoi != null && _gio().difference(cuoi) < hanDung;
    return conMoi ? const ThanhCong(null) : lamMoi();
  }

  Future<KetQua<void>> lamMoi() =>
      _dangLam ??= _lamMoi().whenComplete(() => _dangLam = null);

  Future<KetQua<void>> _lamMoi() async {
    try {
      await _cucBo.thayTatCa(await _xa.danhSach(), _gio());
      return const ThanhCong(null);
    } on DioException {
      return const ThatBai(MatKetNoi());
    }
  }
}

class DanhSachSanPham extends StatelessWidget {
  const DanhSachSanPham({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SanPhamCubit, SanPhamState>(
        builder: (context, s) => RefreshIndicator(
          onRefresh: context.read<SanPhamCubit>().lamMoi,
          child: CustomScrollView(slivers: [
            if (s.loi != null)
              const SliverToBoxAdapter(
                child: Text('Đang hiển thị dữ liệu đã lưu'),
              ),
            if (s.ds.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: s.dangTai
                      ? const CircularProgressIndicator()
                      : const Text('Chưa có sản phẩm'),
                ),
              )
            else
              SliverList.builder(
                itemCount: s.ds.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(s.ds[i].ten),
                  subtitle: Text('${s.ds[i].gia} đ'),
                ),
              ),
          ]),
        ),
      );
}
