# Mã đi kèm giáo trình Phát triển ứng dụng đa nền tảng nâng cao

Mã Dart và Flutter của các ví dụ, bài tập tìm lỗi và thực nghiệm trong giáo trình. Đã chạy với Flutter 3.50.4, Dart 3.14.4.

## Chạy

```bash
flutter create --platforms=android,web --project-name sach .  # bỏ qua nếu đã có android/ và web/
rm -f test/widget_test.dart
flutter pub get
dart run build_runner build
flutter test
flutter run
```

Lệnh `flutter create` chỉ bổ sung thư mục nền tảng còn thiếu, không ghi đè mã đã có. Thêm tham số `--dart-define-from-file=cau_hinh/dev.json` khi cần cấu hình môi trường.

## Vị trí mã

| Thư mục, tệp | Nội dung |
|---|---|
| `lib/cNN.dart`, `lib/cNNb.dart` | Ví dụ của chương NN |
| `lib/loi_NN.dart` | Mã có lỗi cài sẵn trong bài tập chương NN, không dùng cho mục đích khác |
| `lib/main.dart` | Ứng dụng mẫu chạy không cần máy chủ |
| `lib/xem_dong.dart` | Dòng sản phẩm bị tràn để xem trong Flutter Inspector (chương 2); thêm `--dart-define=SUA=true` để xem bản đã sửa |
| `lib/xem_dung.dart` | 20 dòng dùng `watch` và 20 dòng dùng `select` để xem thẻ Rebuild Stats (chương 7); thêm sản phẩm bằng tiện ích `ext.cuahang.them` của VM service |
| `test/` | Kiểm thử của các ví dụ |
| `test/thuc_nghiem/` | Thực nghiệm đếm, kết quả không phụ thuộc máy (chương 2, 4, 7, 8, 9, 13) |
| `integration_test/` | Thực nghiệm đo thời gian, chạy trên thiết bị thật (chương 5, 6, 15) |
| `thuc_nghiem/mien`, `thuc_nghiem/cua_hang` | Ứng dụng cửa hàng ba tầng, tầng Domain là gói Dart riêng; dùng cho thực nghiệm chương 10, 11, 12, 14 |
| `trien_khai/nginx.conf` | Cấu hình NGINX cho bản web (chương 16) |

## Thực nghiệm

```bash
flutter test test/thuc_nghiem
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/do_hieu_nang_test.dart -d <mã thiết bị>
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/do_danh_sach_anh_test.dart -d <mã thiết bị>
```

Chương 10, 11, 12, 14 chạy trên máy tính, không cần thiết bị. Các thay đổi được thử trên bản sao trong thư mục tạm:

```bash
python thuc_nghiem/chay.py 10 11 12 14
```

Mỗi dòng kết quả bắt đầu bằng `KET_QUA`. Ghi kèm mẫu máy, phiên bản hệ điều hành và ngày đo.

Ảnh mẫu trong `test/anh_mau` được tạo trên Linux. Trên hệ điều hành khác, kiểm thử ảnh mẫu có thể lệch; tạo lại bằng `flutter test --update-goldens`.

## Giấy phép

Mã trong kho này theo giấy phép MIT, xem `LICENSE`.
