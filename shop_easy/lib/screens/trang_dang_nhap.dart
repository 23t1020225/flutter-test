import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';
import 'package:shop_easy/screens/trang_chu.dart';
import 'package:shop_easy/screens/trang_tao_tai_khoan.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _mauNau = Color(0xFF743E2D);
  static const _mauChu = Color(0xFF30221E);
  static const _mauChuPhu = Color(0xFF6B5146);

  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _anMatKhau = true;
  bool _dangGui = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                color: const Color(0xFFFFFDFC),
                margin: EdgeInsets.zero,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: const BorderSide(color: Color(0xFFE8D6CA)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      block1(), // Biểu tượng và tiêu đề
                      const SizedBox(height: 20),
                      block2(), // Ô nhập email và mật khẩu
                      const SizedBox(height: 16),
                      block3(), // Nút đăng nhập
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFE8D6CA)),
                      block4(), // Nút tạo tài khoản
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget block1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E6D7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.storefront_outlined,
                size: 19,
                color: Color(0xFF743E2D),
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'ShopHuyTran',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Color(0xFF743E2D),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Đăng nhập',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: _mauChu,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Đăng nhập bằng email để tiếp tục mua sắm.',
          style: TextStyle(color: _mauChuPhu),
        ),
      ],
    );
  }

  Widget block2() {
    const vienThuong = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Color(0xFFD5C1B7)),
    );
    const vienKhiChon = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: _mauNau, width: 2),
    );
    const trangTri = InputDecoration(
      filled: true,
      fillColor: Color(0xFFFCF8F5),
      border: vienThuong,
      enabledBorder: vienThuong,
      focusedBorder: vienKhiChon,
      labelStyle: TextStyle(color: _mauChuPhu),
      prefixIconColor: _mauChuPhu,
      suffixIconColor: _mauChuPhu,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );

    return Column(
      children: [
        TextField(
          controller: _username,
          enabled: !_dangGui,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          cursorColor: _mauNau,
          decoration: trangTri.copyWith(
            labelText: 'Email',
            prefixIcon: const Icon(Icons.mail_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          enabled: !_dangGui,
          obscureText: _anMatKhau,
          autocorrect: false,
          enableSuggestions: false,
          cursorColor: _mauNau,
          decoration: trangTri.copyWith(
            labelText: 'Mật khẩu',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _anMatKhau ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
              onPressed: _dangGui
                  ? null
                  : () => setState(() => _anMatKhau = !_anMatKhau),
              icon: Icon(
                _anMatKhau
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget block3() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: _mauNau,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: _dangGui ? null : _dangNhap,
      child: const Text('Đăng nhập'),
    );
  }

  Future<void> _dangNhap() async {
    if (_dangGui) return;

    final email = _username.text.trim();
    final matKhau = _password.text;
    final messenger = ScaffoldMessenger.of(context);
    const loiDangNhap = SnackBar(content: Text('Đăng nhập thất bại.'));
    if (email.isEmpty || matKhau.isEmpty) {
      messenger.showSnackBar(loiDangNhap);
      return;
    }

    setState(() => _dangGui = true);
    late final bool laAdmin;
    try {
      laAdmin = await guidata1(email, matKhau);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(loiDangNhap);
      return;
    } finally {
      if (mounted) setState(() => _dangGui = false);
    }

    if (!mounted) return;
    _password.clear();
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TrangChuPage(sanPham: getSP(), laAdmin: laAdmin),
      ),
    );
    if (mounted) dangXuat();
  }

  Widget block4() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Bạn chưa có tài khoản?',
          style: TextStyle(color: _mauChuPhu),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: _mauNau),
          onPressed: _dangGui ? null : _moTrangTaoTaiKhoan,
          child: const Text('Tạo tài khoản', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Future<void> _moTrangTaoTaiKhoan() async {
    final ketQua = await Navigator.of(context).push<KetQuaTaoTaiKhoan>(
      MaterialPageRoute(
        builder: (_) => TaoTaiKhoanPage(emailBanDau: _username.text.trim()),
      ),
    );
    if (!mounted || ketQua == null) return;

    _username.text = ketQua.email;
    _password.clear();
    final thongBao = ketQua.canXacNhanEmail
        ? 'Hãy kiểm tra email để xác nhận tài khoản trước khi đăng nhập.'
        : 'Đã tạo tài khoản. Bạn có thể đăng nhập ngay.';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(thongBao)));
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }
}
