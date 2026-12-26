import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';

typedef KetQuaTaoTaiKhoan = ({String email, bool canXacNhanEmail});

class TaoTaiKhoanPage extends StatefulWidget {
  final String emailBanDau;

  const TaoTaiKhoanPage({super.key, this.emailBanDau = ''});

  @override
  State<TaoTaiKhoanPage> createState() => _TaoTaiKhoanPageState();
}

class _TaoTaiKhoanPageState extends State<TaoTaiKhoanPage> {
  final _emailController = TextEditingController();
  final _matKhauController = TextEditingController();
  final _hoTenController = TextEditingController();
  bool _dangGui = false;
  final _mauChinh = const Color(0xFF743E2D);
  static const vienThuong = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: Color(0xFFD5C1B7)),
  );
  static const vienKhiChon = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
    borderSide: BorderSide(color: Color(0xFF743E2D), width: 2),
  );
  static const trangTri = InputDecoration(
    filled: true,
    fillColor: Color(0xFFFCF8F5),
    border: vienThuong,
    enabledBorder: vienThuong,
    focusedBorder: vienKhiChon,
    labelStyle: TextStyle(color: Color(0xFF6B5146)),
    prefixIconColor: Color(0xFF6B5146),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  );

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.emailBanDau;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dangGui,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 440),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDFC),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE8D6CA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    block1(),
                    const SizedBox(height: 12),
                    block2(),
                    const SizedBox(height: 20),
                    block3(),
                    const Divider(height: 24),
                    block4(),
                  ],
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
          'Tạo tài khoản',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF30221E),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Dùng email bạn có thể truy cập để đăng ký.',
          style: TextStyle(color: Color(0xFF6B5146)),
        ),
        const SizedBox(height: 20),
        // Ô nhập họ tên
        TextField(
          controller: _hoTenController,
          enabled: !_dangGui,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          cursorColor: _mauChinh,
          decoration: trangTri.copyWith(
            labelText: 'Họ và tên',
            prefixIcon: const Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        // Ô nhập email
        TextField(
          controller: _emailController,
          enabled: !_dangGui,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          cursorColor: _mauChinh,
          decoration: trangTri.copyWith(
            labelText: 'Email',
            prefixIcon: const Icon(Icons.mail_outline),
          ),
        ),
      ],
    );
  }

  Widget block2() {
    return TextField(
      controller: _matKhauController,
      enabled: !_dangGui,
      obscureText: true,
      cursorColor: _mauChinh,
      decoration: trangTri.copyWith(
        labelText: 'Mật khẩu',
        prefixIcon: const Icon(Icons.lock_outline),
      ),
    );
  }

  Widget block3() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: _mauChinh,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: _dangGui ? null : _taoTaiKhoan,
      child: const Text(
        'Tạo tài khoản',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget block4() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Bạn đã có tài khoản?'),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: _mauChinh),
          onPressed: _dangGui ? null : () => Navigator.pop(context),
          child: const Text(
            'Đăng nhập',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Future<void> _taoTaiKhoan() async {
    final hoTen = _hoTenController.text.trim();
    final email = _emailController.text.trim();
    final matKhau = _matKhauController.text;

    if (email.isEmpty || matKhau.isEmpty || hoTen.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ thông tin.')),
      );
      return;
    }

    setState(() => _dangGui = true);
    try {
      final canXacNhanEmail = await dangKy(email, matKhau, hoTen);
      if (!mounted) return;
      Navigator.pop(context, (email: email, canXacNhanEmail: canXacNhanEmail));
    } catch (error) {
      if (!mounted) return;
      setState(() => _dangGui = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tạo tài khoản thất bại.')));
    }
  }

  @override
  void dispose() {
    _hoTenController.dispose();
    _emailController.dispose();
    _matKhauController.dispose();
    super.dispose();
  }
}
