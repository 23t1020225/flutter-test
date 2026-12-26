# 🧁 ShopHuyTran – Ứng dụng bán bánh ngọt

## 👨‍🎓 Thông tin sinh viên

| Thông tin | Nội dung |
| --- | --- |
| **Họ và tên** | Trần Văn Huy |
| **Mã sinh viên** | 23T1020225 |
| **Trường** | Trường Đại học Khoa học, Đại học Huế |
| **Khoa** | Công nghệ thông tin |
| **Học phần** | Lập trình ứng dụng cho các thiết bị di động |
| **GitHub** | [23t1020225](https://github.com/23t1020225) |

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)

## 📖 Giới thiệu

**ShopHuyTran** là ứng dụng bán bánh ngọt trực tuyến được xây dựng bằng Flutter và Dart. Khách hàng có thể tìm bánh, đặt hàng và theo dõi trạng thái đơn. Quản trị viên sử dụng cùng ứng dụng để cập nhật thực đơn, xử lý đơn hàng và tra cứu tài khoản.

Ứng dụng dùng Dio để gọi API của Supabase. Supabase Auth xác thực người dùng, còn PostgreSQL lưu thông tin sản phẩm, hồ sơ và đơn hàng.

## 📲 Tải ứng dụng

| Nền tảng | Bản tải xuống | Lưu ý |
| --- | --- | --- |
| Android | [Tải ShopEasy.apk](https://github.com/23t1020225/flutter-test/releases/download/shop-easy-v1.0.0-test.1/ShopEasy.apk) | Bản thử nghiệm cũ `v1.0.0-test.1` |
| iOS | [Mở bản build IPA trên GitHub Actions](https://github.com/23t1020225/flutter-test/actions/runs/51658672829) | File `shop_easy-unsigned.ipa` chưa ký |

> Các bản tải xuống có thể thiếu một số tính năng trong mã nguồn hiện tại.

**Android** — Tải file APK về điện thoại và mở file để cài đặt. Các bản phát hành được liệt kê tại [GitHub Releases](https://github.com/23t1020225/flutter-test/releases).

**iOS** — Đăng nhập GitHub, mở bản build và chọn **Artifacts → shop_easy-ios-ipa**. Giải nén tệp tải về để lấy IPA. Bản này cần được ký trước khi cài lên iPhone. Mỗi bản build được lưu 14 ngày. Nếu liên kết đã hết hạn, hãy tìm lần chạy thành công gần nhất trong [quy trình build iOS](https://github.com/23t1020225/flutter-test/actions/workflows/build-ios.yml).

## ✨ Chức năng chính

### Khách hàng

- Đăng ký, đăng nhập, xem hồ sơ cá nhân và đăng xuất.
- Khám phá các loại bánh trên trang chủ, tìm kiếm theo tên và lọc theo danh mục.
- Xem hình ảnh, mô tả, giá bán, mức giảm giá và điểm đánh giá của từng loại bánh.
- Thêm bánh vào giỏ, thay đổi số lượng hoặc vuốt sang trái để xóa.
- Kiểm tra tạm tính, phí giao hàng và tổng tiền trước khi đặt hàng.
- Mở **Cài đặt → Đơn hàng của tôi** để xem lịch sử, chi tiết và trạng thái từng đơn.

### Quản trị viên

- Thêm, sửa và xóa sản phẩm trong thực đơn.
- Xem chi tiết đơn hàng, duyệt hoặc từ chối đơn đang chờ xử lý.
- Tra cứu tài khoản theo tên hoặc email và xem danh sách theo nhóm quản trị viên, khách hàng.

## 🛠️ Công nghệ sử dụng

| Công nghệ | Vai trò |
| --- | --- |
| Flutter và Dart | Xây dựng giao diện và xử lý nghiệp vụ trên thiết bị |
| Dio | Gửi yêu cầu HTTP và nhận dữ liệu từ Supabase |
| Supabase Auth | Đăng ký, đăng nhập và xác thực phiên người dùng |
| PostgreSQL | Lưu dữ liệu, xử lý đơn hàng và kiểm soát quyền truy cập |
| Supabase Storage | Lưu hình ảnh sản phẩm |
| GitHub Actions | Tự động tạo bản IPA thử nghiệm trên macOS |

## 🗄️ Cơ sở dữ liệu

| Bảng | Dữ liệu |
| --- | --- |
| `auth.users` | Tài khoản đăng nhập do Supabase Auth quản lý |
| `profiles` | Tên người dùng, họ tên, email và thông tin cá nhân |
| `admin_users` | ID của các tài khoản được cấp quyền quản trị |
| `products` | Danh mục, tên bánh, hình ảnh, mô tả, giá, giảm giá và điểm đánh giá |
| `orders` | Đơn hàng của từng khách hàng, tổng tiền và trạng thái |
| `order_items` | Sản phẩm, số lượng và đơn giá trong từng đơn hàng |

### Các hàm trên Supabase

| Hàm | Chức năng |
| --- | --- |
| `tao_ho_so()` | Tạo hồ sơ khi có tài khoản mới trong `auth.users` |
| `create_order()` | Tạo đơn hàng và lưu các sản phẩm thuộc đơn |
| `lay_tai_khoan()` | Cung cấp danh sách tài khoản cho quản trị viên |

## 🔐 Phân quyền người dùng

Khách hàng và quản trị viên dùng chung màn hình đăng nhập. Sau khi Supabase Auth xác thực thành công, ứng dụng gọi `kiemTraAdmin(userId)` để kiểm tra ID trong bảng `admin_users`.

- Tài khoản đăng ký mới mặc định có quyền khách hàng.
- Nếu ID có trong `admin_users`, ứng dụng hiển thị thêm tab **Quản trị**.

Ứng dụng dùng vai trò để hiển thị các chức năng phù hợp. Các chính sách Row Level Security (RLS) và kiểm tra quyền trong hàm SQL kiểm soát quyền truy cập dữ liệu trên Supabase.

## 🛒 Quy trình đặt hàng

1. Khách hàng chọn bánh, thêm vào giỏ và điều chỉnh số lượng.
2. Khi khách nhấn **Thanh toán**, ứng dụng gửi danh sách sản phẩm, mã yêu cầu và tổng tiền dự kiến đến `create_order()`.
3. Supabase lưu đơn vào `orders` và từng mặt hàng vào `order_items`. Đơn mới có trạng thái **Chờ duyệt**.
4. Quản trị viên mở **Quản trị → Đơn hàng**, kiểm tra chi tiết rồi duyệt hoặc từ chối.
5. Khách hàng xem kết quả trong **Đơn hàng của tôi**.

> Nút **Thanh toán** hiện tạo đơn hàng trên Supabase. Ứng dụng chưa tích hợp cổng thanh toán trực tuyến.

## 📁 Cấu trúc mã nguồn

| Đường dẫn | Nội dung |
| --- | --- |
| [shop_easy/lib/main.dart](shop_easy/lib/main.dart) | Điểm khởi chạy và giao diện chung |
| [shop_easy/lib/screens/](shop_easy/lib/screens/) | Đăng nhập, đăng ký, trang chủ, danh sách bánh, chi tiết sản phẩm, giỏ hàng và đơn hàng cá nhân |
| [shop_easy/lib/admin/](shop_easy/lib/admin/) | Quản lý sản phẩm, đơn hàng và tài khoản |
| [shop_easy/lib/API/](shop_easy/lib/API/) | Cấu hình Dio và các hàm gọi Supabase |
| [shop_easy/lib/data/](shop_easy/lib/data/) | Mô hình người dùng, sản phẩm và đơn hàng |
| [shop_easy/lib/exercises/](shop_easy/lib/exercises/) | Cài đặt và hồ sơ cá nhân |
| [shop_easy/lib/widgets/](shop_easy/lib/widgets/) | Thành phần giao diện dùng lại |
| [shop_easy/pubspec.yaml](shop_easy/pubspec.yaml) | Phiên bản dự án và thư viện phụ thuộc |
| [.github/workflows/build-ios.yml](.github/workflows/build-ios.yml) | Quy trình tạo và lưu bản IPA thử nghiệm |

## 🚀 Cài đặt và chạy dự án

### Yêu cầu

- Git và Flutter SDK đi kèm phiên bản Dart tương thích với `^3.13.2`.
- Điện thoại, máy ảo hoặc trình duyệt Chrome để chạy thử.
- Kết nối Internet để xác thực tài khoản và truy cập dữ liệu Supabase.
- macOS và Xcode nếu muốn tự tạo bản iOS trên máy cá nhân.

### Tải mã nguồn và cài thư viện

```bash
git clone https://github.com/23t1020225/flutter-test.git
cd flutter-test/shop_easy
flutter doctor
flutter pub get
```

### Cấu hình Supabase

Cấu hình kết nối nằm trong [ket_noi_supabase.dart](shop_easy/lib/API/ket_noi_supabase.dart). Khi dùng một dự án Supabase riêng, hãy thay URL và Publishable Key, tạo các bảng và hàm SQL nêu trên, thiết lập trigger tạo hồ sơ và chính sách RLS tương ứng.

Không đưa khóa `service_role` hoặc mật khẩu tài khoản vào mã nguồn ứng dụng.

### Chạy thử

Chạy trên thiết bị hoặc máy ảo đã kết nối.

```bash
flutter run
```

Chạy trên Chrome.

```bash
flutter run -d chrome
```

## 📦 Tạo bản cài đặt

Chạy các lệnh sau trong thư mục `shop_easy`.

### Android

```bash
flutter build apk --release
```

File đầu ra nằm tại `build/app/outputs/flutter-apk/app-release.apk`. Cấu hình hiện tại dùng khóa debug để ký bản thử nghiệm. Hãy cấu hình khóa phát hành riêng trước khi phân phối chính thức.

### iOS

Trên macOS, thiết lập ký ứng dụng theo [hướng dẫn phát hành iOS của Flutter](https://docs.flutter.dev/deployment/ios), sau đó chạy lệnh dưới đây.

```bash
flutter build ipa --release
```

Sau khi xuất thành công, file IPA nằm trong `build/ios/ipa/`. Quy trình [GitHub Actions](.github/workflows/build-ios.yml) của dự án tạo riêng một bản chưa ký để thử nghiệm.

## 📚 Hướng phát triển

- [ ] Chỉnh sửa hồ sơ cá nhân và quản lý địa chỉ giao hàng.
- [ ] Khôi phục và thay đổi mật khẩu.
- [ ] Lưu sản phẩm yêu thích, đánh giá và bình luận.
- [ ] Tích hợp thanh toán trực tuyến.
- [ ] Gửi thông báo khi trạng thái đơn hàng thay đổi.
- [ ] Thống kê doanh thu cho quản trị viên.
