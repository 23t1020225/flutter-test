import 'package:flutter/material.dart';
import 'package:shop_easy/API/api_admin.dart';

class TrangTaiKhoan extends StatefulWidget {
  const TrangTaiKhoan({super.key});

  @override
  State<TrangTaiKhoan> createState() => _TrangTaiKhoanState();
}

class _TrangTaiKhoanState extends State<TrangTaiKhoan> {
  late Future<List<dynamic>> _futureTaiKhoan;
  String _tuKhoa = '';

  @override
  void initState() {
    super.initState();
    _futureTaiKhoan = layTaiKhoan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: block0(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          block1(),
          const SizedBox(height: 16),
          block2(),
        ],
      ),
    );
  }

  // Thanh tiêu đề
  AppBar block0() {
    return AppBar(
      title: const Text('Quản lý tài khoản'),
    );
  }

  // Thanh tìm kiếm
  Widget block1() {
    return TextField(
      onChanged: (value) {
        setState(() {
          _tuKhoa = value.trim().toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Tìm theo tên hoặc email',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    );
  }

  // Lấy dữ liệu và phân loại tài khoản
  Widget block2() {
    return FutureBuilder<List<dynamic>>(
      future: _futureTaiKhoan,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Không tải được tài khoản.');
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final danhSach = snapshot.data!.where((tk) {
          final ten = (tk['ten'] ?? '').toLowerCase();
          final email = (tk['email'] ?? '').toLowerCase();

          return ten.contains(_tuKhoa) ||
              email.contains(_tuKhoa);
        }).toList();

        final admin = danhSach
            .where((tk) => tk['la_admin'] == true)
            .toList();

        final khachHang = danhSach
            .where((tk) => tk['la_admin'] == false)
            .toList();

        if (danhSach.isEmpty) {
          return const Text('Không tìm thấy tài khoản.');
        }

        return Column(
          children: [
            if (admin.isNotEmpty)
              block3('Quản trị viên', admin),

            if (khachHang.isNotEmpty)
              block3('Khách hàng', khachHang),
          ],
        );
      },
    );
  }

  // Hiển thị từng nhóm tài khoản
  Widget block3(String tieuDe, List danhSach) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$tieuDe (${danhSach.length})',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF743E2D),
          ),
        ),

        const SizedBox(height: 8),

        Card(
          color: const Color(0xFFFFFDF9),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Color(0xFFE9DACD),
            ),
          ),
          child: Column(
            children: [
              for (final tk in danhSach) block4(tk),
            ],
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // Hiển thị thông tin một tài khoản
  Widget block4(Map tk) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFF3E6D7),
        child: Icon(
          tk['la_admin']
              ? Icons.admin_panel_settings
              : Icons.person_outline,
          color: const Color(0xFF743E2D),
        ),
      ),
      title: Text(tk['ten'] ?? ''),
      subtitle: Text(tk['email'] ?? ''),
    );
  }
}