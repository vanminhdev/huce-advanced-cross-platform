import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'du_lieu/co_so_du_lieu.dart';
import 'du_lieu/san_pham_cuc_bo.dart';
import 'ung_dung.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final thuMuc = await getApplicationDocumentsDirectory();
  final db = CoSoDuLieu(
    NativeDatabase.createInBackground(File('${thuMuc.path}/cua_hang.sqlite')),
  );
  final dio = Dio(BaseOptions(
    baseUrl: const String.fromEnvironment('DIA_CHI_API'),
  ));
  runApp(UngDung(dio: dio, cucBo: SanPhamCucBo(db)));
}
