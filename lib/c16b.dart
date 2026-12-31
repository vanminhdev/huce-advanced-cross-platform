import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

class CauHinhApp {
  CauHinhApp({required this.diaChiApi, required this.moiTruong}) {
    final u = Uri.tryParse(diaChiApi);
    if (u == null || !u.hasAuthority) {
      throw StateError('Thiếu hoặc sai DIA_CHI_API: "$diaChiApi"');
    }
    if (moiTruong == 'prod' && u.scheme != 'https') {
      throw StateError('Bản chính thức phải dùng https');
    }
  }

  factory CauHinhApp.tuBienDich() => CauHinhApp(
        diaChiApi: const String.fromEnvironment('DIA_CHI_API'),
        moiTruong: const String.fromEnvironment(
          'MOI_TRUONG',
          defaultValue: 'dev',
        ),
      );

  final String diaChiApi;
  final String moiTruong;
}

abstract interface class BaoLoi {
  Future<void> gui(Object loi, StackTrace? vet, {required bool nang});
}

void ganBaoLoi(BaoLoi bao) {
  FlutterError.onError = (chiTiet) {
    FlutterError.presentError(chiTiet);
    unawaited(bao.gui(chiTiet.exception, chiTiet.stack, nang: false));
  };
  PlatformDispatcher.instance.onError = (loi, vet) {
    unawaited(bao.gui(loi, vet, nang: true));
    return true;
  };
}

enum YeuCauCapNhat { khong, nenCapNhat, batBuoc }

YeuCauCapNhat kiemTraPhienBan({
  required int hienTai,
  required int toiThieu,
  required int moiNhat,
}) {
  if (hienTai < toiThieu) return YeuCauCapNhat.batBuoc;
  if (hienTai < moiNhat) return YeuCauCapNhat.nenCapNhat;
  return YeuCauCapNhat.khong;
}
