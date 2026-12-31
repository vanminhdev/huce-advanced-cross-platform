String? chuyenHuong(bool daDangNhap, Uri uri) {
  final oDangNhap = uri.path == '/dang-nhap';
  if (!daDangNhap) return '/dang-nhap?tu=$uri';
  if (oDangNhap) return uri.queryParameters['tu'] ?? '/';
  return null;
}
