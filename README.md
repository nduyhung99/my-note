# My Note

Ứng dụng ghi chú tiếng Việt tông vàng nắng. Tạo, sửa và tìm ghi chú, ghim ghi chú quan trọng, xóa với tùy chọn hoàn tác. App lưu bằng SQLite trên Android và iOS, có thể ghi chú khi offline.

## Chạy trên Android

Dùng Flutter 3.50.4 với Dart 3.14.4, JDK 21 và Android SDK. Kết nối điện thoại đã bật gỡ lỗi USB, rồi chạy:

```sh
flutter pub get
flutter run
```

Để tạo APK thử nghiệm cho điện thoại Android ARM 64-bit:

```sh
flutter build apk --debug --target-platform android-arm64
```

Mở My Note, tạo một ghi chú, rồi dùng **Chọn ghi chú** trên thẻ **Widget màn hình chính**. Nhấn giữ màn hình chính Android, vào **Tiện ích** và thêm **My Note**. Widget sẽ hiện ghi chú đã chọn và mở thẳng ghi chú khi chạm. Mỗi widget My Note trên cùng điện thoại dùng chung ghi chú được chọn.

## iOS và bản xem trước

Mã Flutter dùng chung và icon iOS đã có trong repo. Build iOS cần macOS và Xcode. WidgetKit thuộc giai đoạn tiếp theo.

Chạy `flutter run -d chrome` để thử giao diện trên web. Ghi chú ở bản web lưu trong trình duyệt. Widget màn hình chính cần bản Android.

```sh
flutter analyze
flutter test
```
