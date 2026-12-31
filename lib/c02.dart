import 'package:material_ui/material_ui.dart';

class NutYeuThich extends StatefulWidget {
  const NutYeuThich({super.key, required this.onDoi});
  final ValueChanged<bool> onDoi;

  @override
  State<NutYeuThich> createState() => _NutYeuThichState();
}

class _NutYeuThichState extends State<NutYeuThich> {
  bool _thich = false;

  @override
  Widget build(BuildContext context) => IconButton(
        icon: Icon(_thich ? Icons.favorite : Icons.favorite_border),
        tooltip: 'Yêu thích',
        onPressed: () {
          setState(() => _thich = !_thich);
          widget.onDoi(_thich);
        },
      );
}

class Sp {
  const Sp(this.ten, this.gia, this.anh);
  final String ten, anh;
  final int gia;
}

Widget dong(Sp sp) =>
Row(
  children: [
    ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(sp.anh, width: 72, height: 72, fit: BoxFit.cover),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: Text(sp.ten, maxLines: 2, overflow: TextOverflow.ellipsis),
    ),
    Text('${sp.gia} đ'),
  ],
)
;
