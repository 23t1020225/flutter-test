import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart' show layDanhSachDonHang;
import 'package:shop_easy/API/api_admin.dart';
import 'package:shop_easy/data/don_hang.dart';

class TrangDonHangAdmin extends StatefulWidget {
  const TrangDonHangAdmin({super.key});

  @override
  State<TrangDonHangAdmin> createState() => _TrangDonHangAdminState();
}

class _TrangDonHangAdminState extends State<TrangDonHangAdmin> {
  static const _mauNau = Color(0xFF743E2D);
  static const _mauKem = Color(0xFFF8EFE5);
  static const _mauThe = Color(0xFFFFFDF9);
  static const _mauVien = Color(0xFFE9DACD);
  static const _mauDo = Color(0xFFA23731);

  late Future<List<DonHang>> _futureDonHang;
  bool _dangXuLy = false;

  @override
  void initState() {
    super.initState();
    _futureDonHang = layDanhSachDonHang(idKhachHang: null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: block0(), body: block1());
  }

  AppBar block0() {
    return AppBar(
      title: const Text('Đơn hàng'),
      actions: [
        IconButton(
          tooltip: 'Tải lại',
          onPressed: _dangXuLy ? null : _taiLai,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget block1() {
    return FutureBuilder<List<DonHang>>(
      future: _futureDonHang,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: _mauNau));
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: _taiLai,
              child: const Text('Không tải được đơn hàng. Thử lại'),
            ),
          );
        }

        final danhSach = snapshot.data ?? [];
        if (danhSach.isEmpty) {
          return const Center(child: Text('Chưa có đơn hàng.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: danhSach.length,
          itemBuilder: (context, index) => block2(danhSach[index]),
          separatorBuilder: (_, _) => const SizedBox(height: 6),
        );
      },
    );
  }

  Widget block2(DonHang don) {
    final choDuyet = don.trangThai == 'pending';
    final ngayDat = MaterialLocalizations.of(context)
        .formatCompactDate(don.ngayDat);

    return Card(
      color: _mauThe,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _mauVien),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text('Đơn #${don.maNgan}'),
            subtitle: Text('$ngayDat · ${_tien(don.tongTien)}'),
            onTap: () => _xemChiTiet(don),
            trailing: const Icon(Icons.chevron_right),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(don.nhanTrangThai),
                backgroundColor: _mauKem,
              ),
            ),
          ),
          if (choDuyet)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: _mauDo),
                    onPressed: _dangXuLy
                        ? null
                        : () => _xuLyDon(don, duyet: false),
                    child: const Text('Từ chối'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _mauNau,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _dangXuLy
                        ? null
                        : () => _xuLyDon(don, duyet: true),
                    child: const Text('Duyệt đơn'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget block3(BuildContext context, DonHang don) {
    return AlertDialog(
      title: const Text('Chi tiết đơn hàng'),
      scrollable: true,
      content: SizedBox(
        width: 360,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mã đơn'),
            SelectableText(don.id),
            const SizedBox(height: 8),
            const Text('UID khách hàng'),
            SelectableText(don.khachHangId),
            const Divider(height: 22),
            for (final mon in don.cacMon)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${mon.ten} × ${mon.soLuong} · ${_tien(mon.donGia)}/món',
                ),
              ),
            const Divider(height: 22),
            Text('Phí giao hàng ${_tien(don.phiGiaoHang)}'),
            const SizedBox(height: 4),
            Text(
              'Tổng cộng ${_tien(don.tongTien)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }

  void _taiLai() {
    setState(() => _futureDonHang = layDanhSachDonHang(idKhachHang: null));
  }

  void _xemChiTiet(DonHang don) {
    showDialog<void>(
      context: context,
      builder: (context) => block3(context, don),
    );
  }

  Future<void> _xuLyDon(DonHang don, {required bool duyet}) async {
    if (_dangXuLy) return;
    final tenThaoTac = duyet ? 'Duyệt đơn' : 'Từ chối đơn';
    final dongY = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tenThaoTac),
        content: Text('$tenThaoTac #${don.maNgan}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    if (dongY != true || !mounted || _dangXuLy) return;

    setState(() => _dangXuLy = true);
    var thongBao = duyet ? 'Đã duyệt đơn.' : 'Đã từ chối đơn.';
    try {
      final daCapNhat = await capNhatTrangThaiDon(don.id, duyet: duyet);
      if (!daCapNhat) thongBao = 'Đơn này đã được xử lý hoặc bạn thiếu quyền.';
    } catch (_) {
      thongBao = 'Chưa xác nhận được kết quả xử lý đơn.';
    } finally {
      if (mounted) {
        setState(() {
          _dangXuLy = false;
          _futureDonHang = layDanhSachDonHang(idKhachHang: null);
        });
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(thongBao)));
  }

  String _tien(int gia) {
    final soTien = gia.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return '$soTien đ';
  }
}
