# ITLingo

ITLingo là ứng dụng Flutter dành cho Android, giúp tra cứu và luyện tập thuật ngữ công nghệ thông tin bằng tiếng Việt. Dữ liệu từ điển được lưu trên thiết bị.

## Tính năng chính

- Tra cứu theo chuyên ngành, tìm kiếm, thêm, sửa, xóa và lưu yêu thích.
- Xem thuật ngữ liên quan, nghe phát âm tiếng Anh và mở nguồn tham khảo.
- Làm quiz, ôn lại câu sai, theo dõi chuỗi ngày học và tiến độ.
- Tô sáng thuật ngữ trong văn bản hoặc ảnh qua OCR.
- Chia sẻ và quét mã QR của bộ thuật ngữ.
- Đổi giao diện sáng/tối và cỡ chữ.

## Công nghệ

- Flutter, Dart, `material_ui` và `provider` cho giao diện và quản lý trạng thái.
- `sqflite`, `path` và `shared_preferences` cho lưu trữ.
- `image_picker`, `google_mlkit_text_recognition` cho ảnh và OCR.
- `qr_flutter`, `mobile_scanner` cho mã QR.
- `flutter_tts`, `url_launcher` cho phát âm và mở liên kết.
- `flutter_test`, `flutter_lints` cho kiểm thử và kiểm tra mã.

## Cấu trúc lib

```text
lib/
  main.dart       Điểm khởi chạy ứng dụng
  config/         Hằng số và giao diện
  data/           Truy cập SQLite
  models/         Mô hình thuật ngữ
  providers/      Dữ liệu và cài đặt dùng chung
  screens/        Các màn hình
  services/       Logic tìm kiếm, quiz, OCR, QR và tiến độ
  widgets/        Thành phần giao diện dùng lại
```

## Chạy ứng dụng

Yêu cầu Flutter 3.50.4, Android SDK và thiết bị hoặc máy ảo Android API 24 trở lên.

```bash
flutter pub get
flutter run
flutter test
flutter build apk --release
```

APK release nằm tại `build/app/outputs/flutter-apk/app-release.apk`.

## Phân công

- **Lam** — Dữ liệu và logic.
- **Hân** — Giao diện và thiết bị.
