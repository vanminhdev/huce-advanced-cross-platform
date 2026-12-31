import 'package:material_ui/material_ui.dart';

class DangNhapViewModel extends ChangeNotifier {
  DangNhapViewModel(this.context, this._dangNhap);
  final BuildContext context;
  final Future<void> Function(String email, String matKhau) _dangNhap;
  bool dangGui = false;

  Future<void> gui(String email, String matKhau) async {
    dangGui = true;
    notifyListeners();
    await _dangNhap(email.trim(), matKhau);
    dangGui = false;
    notifyListeners();
    Navigator.of(context).pushReplacementNamed('/trang-chu');
  }
}
