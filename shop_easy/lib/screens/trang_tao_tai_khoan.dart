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
  bool _dangGui = false;

  final _mauChinh = const Color(0xFF743E2D);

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
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDFC),
                  borderRadius: BorderRadius.circular(20),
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
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: _mauChinh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Shop Easy',
              style: TextStyle(color: _mauChinh, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Tạo tài khoản',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Dùng email bạn có thể truy cập để đăng ký.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _emailController,
          enabled: !_dangGui,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.mail_outline, color: _mauChinh),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
      decoration: InputDecoration(
        labelText: 'Mật khẩu',
        prefixIcon: Icon(Icons.lock_outline, color: _mauChinh),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
    final email = _emailController.text.trim();
    final matKhau = _matKhauController.text;

    if (email.isEmpty || matKhau.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email và mật khẩu.')),
      );
      return;
    }

    setState(() => _dangGui = true);
    try {
      final canXacNhanEmail = await dangKy(email, matKhau);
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
    _emailController.dispose();
    _matKhauController.dispose();
    super.dispose();
  }
}
