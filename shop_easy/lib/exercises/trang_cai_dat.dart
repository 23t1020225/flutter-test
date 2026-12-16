import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';
import 'package:shop_easy/admin/trang_don_hang.dart';
import 'package:shop_easy/data/Users.dart';
import 'package:shop_easy/exercises/trang_ho_so.dart';
import 'package:shop_easy/screens/trang_dang_nhap.dart';
import 'package:shop_easy/screens/trang_don_hang_cua_toi.dart';

class CaiDatScreen extends StatefulWidget {
  const CaiDatScreen({super.key, this.trongTab = false, this.laAdmin});

  final bool trongTab;
  final bool? laAdmin;

  @override
  State<CaiDatScreen> createState() => _CaiDatScreenState();
}

class _CaiDatScreenState extends State<CaiDatScreen> {
  static const _mauNau = Color(0xFF743E2D);
  static const _mauChuPhu = Color(0xFF674E43);
  static const _mauThe = Color(0xFFFFFDFB);
  static const _mauVien = Color(0xFFE8D7CB);
  static const _mauDo = Color(0xFF943A33);

  late final Future<Users> _hoSo;

  bool get _laAdmin => widget.laAdmin ?? laQuanTriVien;

  @override
  void initState() {
    super.initState();
    _hoSo = getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.trongTab,
        title: const Text('Cài đặt'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              block1(),
              const SizedBox(height: 18),
              block2(),
              const SizedBox(height: 16),
              block3(),
            ],
          ),
        ),
      ),
    );
  }

  // Thẻ tài khoản đang đăng nhập.
  Widget block1() {
    return FutureBuilder<Users>(
      future: _hoSo,
      builder: (context, snapshot) {
        final taiKhoan = snapshot.data ?? taiKhoanDangNhap;
        final ten = taiKhoan?.tenHienThi ?? 'Tài khoản ShopEasy';
        final email = taiKhoan?.email ?? '';
        final coTen = ten.isNotEmpty && ten != email;
        final cacTu = ten.split(' ').where((tu) => tu.isNotEmpty).toList();
        final chuCai = cacTu.length > 1
            ? '${cacTu[cacTu.length - 2].characters.first}${cacTu.last.characters.first}'
            : ten.characters.take(2).join();
        final vaiTro = _laAdmin ? 'Quản trị viên' : 'Khách hàng';
        final mauVaiTro = _laAdmin ? const Color(0xFF513B70) : _mauNau;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF4E5D7), Color(0xFFFBF1E7)],
            ),
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: _mauVien),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: _mauNau,
                foregroundColor: Colors.white,
                child: coTen
                    ? Text(
                        chuCai.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                    : const Icon(Icons.person_outline),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ten,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (coTen && email.isNotEmpty)
                      Text(email, style: const TextStyle(color: _mauChuPhu)),
                    const SizedBox(height: 8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: _laAdmin ? const Color(0xFFF7F0FF) : _mauThe,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          vaiTro,
                          style: TextStyle(
                            color: mauVaiTro,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Mỗi vai trò có lối vào đơn hàng riêng.
  Widget block2() {
    return Card(
      margin: EdgeInsets.zero,
      color: _mauThe,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: _mauVien),
      ),
      child: Column(
        children: [
          _mucCaiDat(
            icon: Icons.person_outline,
            tieuDe: 'Thông tin của tôi',
            moTa: 'Họ tên và email tài khoản',
            trang: Myin4(hoSo: _hoSo, laAdmin: _laAdmin),
          ),
          const Divider(height: 1, color: _mauVien),
          if (_laAdmin)
            _mucCaiDat(
              icon: Icons.assignment_outlined,
              tieuDe: 'Quản lý đơn hàng',
              moTa: 'Xem các đơn cần duyệt',
              trang: const TrangDonHangAdmin(),
            )
          else
            _mucCaiDat(
              icon: Icons.receipt_long_outlined,
              tieuDe: 'Đơn hàng của tôi',
              moTa: 'Xem lịch sử và trạng thái đơn',
              trang: const TrangDonHangCuaToi(),
            ),
        ],
      ),
    );
  }

  Widget block3() {
    return OutlinedButton.icon(
      onPressed: _xacNhanDangXuat,
      icon: const Icon(Icons.logout),
      label: const Text('Đăng xuất'),
      style: OutlinedButton.styleFrom(
        foregroundColor: _mauDo,
        backgroundColor: _mauThe,
        side: const BorderSide(color: Color(0xFFDEAFA8)),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _mucCaiDat({
    required IconData icon,
    required String tieuDe,
    required String moTa,
    required Widget trang,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFF4E6D7),
        foregroundColor: _mauNau,
        child: Icon(icon, size: 21),
      ),
      title: Text(tieuDe, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(moTa, style: const TextStyle(color: _mauChuPhu)),
      trailing: const Icon(Icons.chevron_right, color: _mauNau),
      onTap: () =>
          Navigator.of(context)
              .push<void>(MaterialPageRoute<void>(builder: (_) => trang)),
    );
  }

  Future<void> _xacNhanDangXuat() async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn có muốn đăng xuất khỏi ShopEasy?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất', style: TextStyle(color: _mauDo)),
          ),
        ],
      ),
    );
    if (dongY != true || !mounted) return;

    dangXuat();
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }
}
