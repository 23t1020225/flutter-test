// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shop_easy/screens/trang_dang_nhap.dart';
import 'package:shop_easy/screens/trang_danh_sach_san_pham.dart';
import 'package:shop_easy/screens/trang_tao_tai_khoan.dart';

import 'package:shop_easy/main.dart';

void main() {
  testWidgets('Giữ màn hình đăng nhập khi tài khoản và mật khẩu trống', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.text('Đăng nhập thất bại.'), findsOneWidget);
    expect(find.byType(DanhSachPage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Hiện và ẩn lại mật khẩu đăng nhập', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 441));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());
    final matKhau = find.byType(TextField).last;
    expect(tester.widget<TextField>(matKhau).obscureText, isTrue);

    await tester.tap(find.byTooltip('Hiện mật khẩu'));
    await tester.pump();
    expect(tester.widget<TextField>(matKhau).obscureText, isFalse);

    await tester.tap(find.byTooltip('Ẩn mật khẩu'));
    await tester.pump();
    expect(tester.widget<TextField>(matKhau).obscureText, isTrue);
  });

  testWidgets('Mở trang tạo tài khoản và yêu cầu nhập mật khẩu', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField).first, 'ban@example.com');
    final moDangKy = find.widgetWithText(TextButton, 'Tạo tài khoản');
    await tester.ensureVisible(moDangKy);
    await tester.tap(moDangKy);
    await tester.pumpAndSettle();

    expect(find.byType(TaoTaiKhoanPage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
    expect(find.text('ban@example.com'), findsOneWidget);

    expect(find.byType(TextField), findsNWidgets(2));

    final taoTaiKhoan = find.widgetWithText(ElevatedButton, 'Tạo tài khoản');
    await tester.ensureVisible(taoTaiKhoan);
    await tester.tap(taoTaiKhoan);
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập email và mật khẩu.'), findsOneWidget);
    expect(find.byType(TaoTaiKhoanPage), findsOneWidget);

    final quayVeDangNhap = find.widgetWithText(TextButton, 'Đăng nhập');
    await tester.ensureVisible(quayVeDangNhap);
    await tester.tap(quayVeDangNhap);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
