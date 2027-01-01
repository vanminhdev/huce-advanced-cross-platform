// Chương 3: chuyển hướng khi hết phiên. Thời gian giả lập, phiên hết hạn sau 30 giây.
// Chạy: flutter test test/thuc_nghiem/het_phien_test.dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sach/c03.dart';

String diaChi() => router.routerDelegate.currentConfiguration.uri.toString();
void ghi(String s) => debugPrint('KET_QUA 3 $s');

void main() {
  testWidgets('3 hết phiên', (t) async {
    await t.pumpWidget(MaterialApp.router(routerConfig: router));
    await t.pumpAndSettle();

    router.go('/san-pham/7');
    await t.pumpAndSettle();
    ghi('chưa đăng nhập, mở /san-pham/7: ${diaChi()}');
    expect(diaChi(), '/dang-nhap?tu=%2Fsan-pham%2F7');

    phien.dat(true);
    Timer(const Duration(seconds: 30), () => phien.dat(false));
    await t.pumpAndSettle();
    ghi('sau khi đăng nhập: ${diaChi()}');
    expect(diaChi(), '/san-pham/7');

    router.go('/san-pham/12?mau=do');
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 28));
    expect(diaChi(), '/san-pham/12?mau=do');
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    ghi('hết phiên: ${diaChi()}');
    expect(diaChi(), startsWith('/dang-nhap?tu='));
    phien.dat(true);
    await t.pumpAndSettle();
    ghi('đăng nhập lại: ${diaChi()}');
    expect(diaChi(), '/san-pham/12?mau=do');

    for (final tu in ['https://xau.example/lua', '//xau.example/lua', r'/\xau.example/lua']) {
      phien.daDangNhap = false;
      router.go('/dang-nhap?tu=${Uri.encodeComponent(tu)}');
      await t.pumpAndSettle();
      phien.dat(true);
      await t.pumpAndSettle();
      ghi('tu=$tu: ${diaChi()}');
      expect(diaChi(), '/san-pham', reason: tu);
    }
  });
}
