import 'package:dio/dio.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'du_lieu/san_pham_cuc_bo.dart';
import 'ung_dung.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final thuMuc = await getApplicationDocumentsDirectory();
  Hive.init(thuMuc.path);
  final hop = await Hive.openBox<Map<dynamic, dynamic>>('san_pham');
  final dio = Dio(BaseOptions(
    baseUrl: const String.fromEnvironment('DIA_CHI_API'),
  ));
  runApp(UngDung(dio: dio, cucBo: SanPhamCucBo(hop)));
}
