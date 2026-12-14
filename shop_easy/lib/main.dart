import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:shop_easy/screens/trang_dang_nhap.dart';

void main() {
  DevicePreview.enable();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 255, 255, 255),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
           actionsPadding: EdgeInsets.only(right: 10),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color.fromARGB(255, 255, 255, 255),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F5F2),
      ),
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}
