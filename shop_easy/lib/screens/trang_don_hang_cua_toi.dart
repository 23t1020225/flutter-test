import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';
import 'package:shop_easy/data/don_hang.dart';

class TrangDonHangCuaToi extends StatefulWidget {
  const TrangDonHangCuaToi({super.key});

  @override
  State<TrangDonHangCuaToi> createState() => _TrangDonHangCuaToiState();
}

class _TrangDonHangCuaToiState extends State<TrangDonHangCuaToi> {
  static const _mauNau = Color(0xFF743E2D);
  static const _mauThe = Color(0xFFFFFDFB);
  static const _mauVien = Color(0xFFE8D7CB);

  late Future<List<DonHang>> _donHang;

  @override
  void initState() {
    super.initState();
    _donHang = layDonHangCuaToi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: block0(), body: block1());
  }

  AppBar block0() {
    return AppBar(
      title: const Text('Đơn hàng của tôi'),
      actions: [
        IconButton(
          tooltip: 'Tải lại đơn hàng',
          onPressed: _taiLai,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget block1() {
    return FutureBuilder<List<DonHang>>(
      future: _donHang,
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
          return const Center(child: Text('Bạn chưa có đơn hàng.'));
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: danhSach.length,
              itemBuilder: (_, index) => block2(danhSach[index]),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
            ),
          ),
        );
      },
    );
  }

  Widget block2(DonHang don) {
    final ngayDat = MaterialLocalizations.of(context)
        .formatCompactDate(don.ngayDat);
    final mauTrangThai = switch (don.trangThai) {
      'confirmed' => const Color(0xFFE4F2E6),
      'rejected' || 'cancelled' => const Color(0xFFFBE7E3),
      _ => const Color(0xFFFFF0D2),
    };

    return Card(
      margin: EdgeInsets.zero,
      color: _mauThe,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _mauVien),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        title: Text(
          'Đơn #${don.maNgan}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$ngayDat · ${_tien(don.tongTien)}'),
            const SizedBox(height: 5),
            Chip(
              label: Text(don.nhanTrangThai),
              backgroundColor: mauTrangThai,
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: _mauNau),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => block3(context, don),
        ),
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
            SelectableText('Mã đơn ${don.id}'),
            Text(don.nhanTrangThai),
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
    setState(() => _donHang = layDonHangCuaToi());
  }

  String _tien(int gia) {
    final soTien = gia.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return '$soTien đ';
  }
}
