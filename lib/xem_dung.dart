import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'c07.dart' show GioHang;

class DongWatch extends StatelessWidget {
  const DongWatch(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) {
    final sl = context.watch<GioHang>().dong[id] ?? 0;
    return SizedBox(height: 20, child: Text('Sản phẩm $id: $sl'));
  }
}

class DongSelect extends StatelessWidget {
  const DongSelect(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) {
    final sl = context.select<GioHang, int>((g) => g.dong[id] ?? 0);
    return SizedBox(height: 20, child: Text('Sản phẩm $id: $sl'));
  }
}

void main() {
  final gio = GioHang();
  registerExtension('ext.cuahang.them', (_, _) async {
    gio.them(1);
    return ServiceExtensionResponse.result('{}');
  });
  runApp(
    ChangeNotifierProvider.value(
      value: gio,
      child: MaterialApp(
        home: Scaffold(
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: ListView(children: [for (var i = 1; i <= 20; i++) DongWatch(i)])),
              Expanded(child: ListView(children: [for (var i = 1; i <= 20; i++) DongSelect(i)])),
            ],
          ),
        ),
      ),
    ),
  );
}
