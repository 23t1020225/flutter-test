import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';
import 'package:shop_easy/data/Users.dart';

class Myin4 extends StatefulWidget {
  const Myin4({super.key, this.hoSo, this.laAdmin});

  final Future<Users>? hoSo;
  final bool? laAdmin;

  @override
  State<Myin4> createState() => _Myin4State();
}

class _Myin4State extends State<Myin4> {
  late Future<Users> _hoSo;

  @override
  void initState() {
    super.initState();
    _hoSo = widget.hoSo ?? getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thông tin của tôi')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [block1()],
          ),
        ),
      ),
    );
  }

  Widget block1() {
    return FutureBuilder<Users>(
      future: _hoSo,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final taiKhoan = snapshot.data ?? taiKhoanDangNhap;
        final laAdmin = widget.laAdmin ?? laQuanTriVien;
        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: const Color(0xFFFFFDFB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
            side: const BorderSide(color: Color(0xFFE8D7CB)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (taiKhoan != null) block2(taiKhoan, laAdmin),
                if (snapshot.hasError)
                  TextButton(
                    onPressed: () => setState(() => _hoSo = getProfile()),
                    child: const Text('Không tải được hồ sơ. Thử lại'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget block2(Users taiKhoan, bool laAdmin) {
    final ten = taiKhoan.tenHienThi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (taiKhoan.image.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CircleAvatar(
              radius: 28,
              foregroundImage: NetworkImage(taiKhoan.image),
              child: const Icon(Icons.person_outline),
            ),
          ),
        _dongThongTin('Họ tên', ten == taiKhoan.email ? 'Chưa cập nhật' : ten),
        _dongThongTin('Email', taiKhoan.email),
        _dongThongTin('Vai trò', laAdmin ? 'Quản trị viên' : 'Khách hàng'),
        if (taiKhoan.gender.isNotEmpty)
          _dongThongTin('Giới tính', taiKhoan.gender),
        if (taiKhoan.birthDate.isNotEmpty)
          _dongThongTin('Ngày sinh', taiKhoan.birthDate),
      ],
    );
  }

  Widget _dongThongTin(String nhan, String noiDung) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nhan, style: const TextStyle(color: Color(0xFF674E43))),
          SelectableText(noiDung),
        ],
      ),
    );
  }
}
