# 🛍️ ShopEasy

**ShopEasy** là ứng dụng mua sắm mẫu được phát triển bằng **Flutter** và **Dart**. Ứng dụng dùng **Dio** để gọi [DummyJSON API](https://dummyjson.com/) khi đăng nhập và lấy dữ liệu sản phẩm.

## 📲 Tải bản cài thử Android

### ⬇️ [Tải ShopEasy.apk — v1.0.0](https://github.com/23t1020225/flutter-test/releases/download/shop-easy-v1.0.0-test.1/ShopEasy.apk)

Tải file `.apk` về điện thoại Android rồi mở file để cài đặt. Bản cài thử hỗ trợ **ARM64**, **ARM 32-bit** và **x86-64**.

[📦 Xem bản phát hành trên GitHub](https://github.com/23t1020225/flutter-test/releases/tag/shop-easy-v1.0.0-test.1)

## ✨ Chức năng

- 🔐 **Đăng nhập** qua DummyJSON API.
- 🔎 **Tìm sản phẩm** theo từ khóa và lọc theo danh mục.
- 📱 **Xem chi tiết sản phẩm** gồm hình ảnh, giá, đánh giá và mô tả.
- 🛒 **Quản lý giỏ hàng** bằng cách thêm, xóa, thay đổi số lượng và xem tổng tiền.
- 💳 **Mô phỏng mua ngay và thanh toán**.

## 🚀 Chạy dự án

Cài **Flutter SDK** hỗ trợ **Dart 3.13.2** theo cấu hình trong `pubspec.yaml`. Để chạy bản Android, kết nối điện thoại hoặc mở trình giả lập.

```bash
git clone https://github.com/23t1020225/flutter-test.git
cd flutter-test/shop_easy
flutter pub get
flutter run
```

🌐 Ứng dụng cần kết nối Internet để đăng nhập và tải dữ liệu từ DummyJSON.

## 📁 Cấu trúc mã nguồn

| Đường dẫn | Nội dung |
| --- | --- |
| `shop_easy/lib/main.dart` | Điểm khởi chạy ứng dụng |
| `shop_easy/lib/screens/` | Màn hình đăng nhập, sản phẩm và giỏ hàng |
| `shop_easy/lib/API/` | Các hàm gọi API bằng Dio |
| `shop_easy/lib/data/` | Mô hình và dữ liệu mẫu |
| `shop_easy/lib/widgets/` | Các thành phần giao diện dùng lại |
