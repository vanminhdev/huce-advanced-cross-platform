import 'package:material_ui/material_ui.dart';

const ten = 'Bàn phím cơ không dây 87 phím, đèn nền trắng';

class DongSanPham extends StatelessWidget {
  const DongSanPham({super.key, required this.daSua});
  final bool daSua;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const Icon(Icons.keyboard, size: 72),
          const SizedBox(width: 12),
          if (daSua)
            const Expanded(
              child: Text(ten, maxLines: 2, overflow: TextOverflow.ellipsis),
            )
          else
            const Text(ten),
          const Text('890.000 đ'),
        ],
      );
}

void main() => runApp(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: DongSanPham(daSua: bool.fromEnvironment('SUA')),
            ),
          ),
        ),
      ),
    );
