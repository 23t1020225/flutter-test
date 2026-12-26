import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart' show getSP;
import 'package:shop_easy/API/api_admin.dart';
import 'package:shop_easy/admin/trang_don_hang.dart';
import 'package:shop_easy/data/product.dart';
import 'package:shop_easy/admin/trang_tai_khoan.dart';

class TrangQuanTriPage extends StatefulWidget {
  const TrangQuanTriPage({super.key, this.sanPhamBanDau});

  final Future<List<Product>>? sanPhamBanDau;

  @override
  State<TrangQuanTriPage> createState() => _TrangQuanTriPageState();
}

class _TrangQuanTriPageState extends State<TrangQuanTriPage> {
  static const _mauNau = Color(0xFF743E2D);
  static const _mauNauDam = Color(0xFF503026);
  static const _mauNen = Color(0xFFFBF7F0);
  static const _mauThe = Color(0xFFFFFDF9);
  static const _mauKem = Color(0xFFF3E6D7);
  static const _mauVien = Color(0xFFE9DACD);
  static const _mauChu = Color(0xFF30221E);
  static const _mauChuPhu = Color(0xFF755D51);
  static const _mauXoa = Color(0xFFA23731);
  static const _danhMuc = [
    'Bánh kem',
    'Bánh ngọt',
    'Bánh mì',
    'Bánh mì phô mai',
  ];

  late Future<List<Product>> _futureSP;
  bool _dangCapNhat = false;

  @override
  void initState() {
    super.initState();
    _futureSP = widget.sanPhamBanDau ?? getSP();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mauNen,
      appBar: block0(),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: FutureBuilder<List<Product>>(
              future: _futureSP,
              builder: (context, snapshot) {
                final sanPham = snapshot.data ?? [];
                final viTriAnh = sanPham.indexWhere(
                  (sp) => sp.thumbnail.isNotEmpty,
                );
                final dangTai =
                    snapshot.connectionState != ConnectionState.done;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  children: [
                    block1(viTriAnh < 0 ? null : sanPham[viTriAnh]),
                    const SizedBox(height: 18),
                    block2(
                      sanPham.length,
                      dangTai: dangTai,
                      taiLoi: snapshot.hasError,
                    ),
                    if (!dangTai && !snapshot.hasError)
                      for (final sp in sanPham) block3(sp),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Block 0: Thanh tiêu đề.
  AppBar block0() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: _mauThe,
      foregroundColor: _mauNau,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _mauKem,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.storefront_outlined, size: 19),
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'ShopHuyTran',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: _mauNau),
          onPressed: () {
            Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const TrangDonHangAdmin()),
            );
          },
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: const Text('Đơn hàng'),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: _mauNau),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TrangTaiKhoan()),
            );
          },
          icon: const Icon(Icons.people_outline, size: 18),
          label: const Text('Tài khoản'),
        ),
      ],
    );
  }

  // Block 1: Khung quản lý với nút thêm bánh.
  Widget block1(Product? sp) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: _mauNauDam)),
          if (sp != null)
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.53,
                  heightFactor: 1,
                  child: Image.network(
                    sp.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_mauNauDam, _mauNauDam, Color(0x00503026)],
                  stops: [0, 0.46, 0.76],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quản lý\nsản phẩm',
                  style: TextStyle(
                    color: _mauNen,
                    fontSize: 29,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _mauKem,
                    foregroundColor: _mauNauDam,
                  ),
                  onPressed: _dangCapNhat ? null : () => _moFormSanPham(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Thêm bánh'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Block 2: Tiêu đề và trạng thái danh sách.
  Widget block2(int soLuong, {required bool dangTai, required bool taiLoi}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Danh sách bánh',
                style: TextStyle(
                  color: _mauChu,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (!dangTai && !taiLoi)
              Text(
                '$soLuong sản phẩm',
                style: const TextStyle(color: _mauChuPhu),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (dangTai)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(color: _mauNau)),
          )
        else if (taiLoi)
          Center(
            child: TextButton(
              onPressed: _taiLai,
              style: TextButton.styleFrom(foregroundColor: _mauNau),
              child: const Text('Không tải được sản phẩm. Thử lại'),
            ),
          )
        else if (soLuong == 0)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text(
              'Chưa có sản phẩm.',
              style: TextStyle(color: _mauChuPhu),
            ),
          ),
      ],
    );
  }

  // Block 3: Một dòng sản phẩm.
  Widget block3(Product sp) {
    final gia = sp.price.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    const anhTrong = ColoredBox(
      color: _mauKem,
      child: Center(child: Icon(Icons.cake_outlined, color: _mauNau)),
    );

    return Card(
      color: _mauThe,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: _mauVien),
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 54,
                child: sp.thumbnail.isEmpty
                    ? anhTrong
                    : Image.network(
                        sp.thumbnail,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => anhTrong,
                      ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sp.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _mauChu,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 8,
                    children: [
                      Text(
                        sp.category,
                        style: const TextStyle(color: _mauChuPhu, fontSize: 12),
                      ),
                      Text(
                        '$gia đ',
                        style: const TextStyle(
                          color: _mauNau,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _mauNau,
                side: const BorderSide(color: _mauVien),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: _dangCapNhat ? null : () => _moFormSanPham(sp: sp),
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: const Text('Sửa'),
            ),
          ],
        ),
      ),
    );
  }

  // Block 4: Biểu mẫu thêm hoặc sửa bánh.
  Widget block4(
    BuildContext context,
    Product? sp,
    GlobalKey<FormState> khoaForm,
  ) {
    final danhMuc = {..._danhMuc, if (sp != null) sp.category};
    final duLieu = <String, dynamic>{};

    return AlertDialog(
      backgroundColor: _mauThe,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      scrollable: true,
      title: Text(
        sp == null ? 'Thêm bánh' : 'Sửa sản phẩm',
        style: const TextStyle(color: _mauChu, fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 360,
        child: Form(
          key: khoaForm,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: sp?.title,
                decoration: _oNhap('Tên bánh'),
                validator: (value) {
                  final ten = value?.trim() ?? '';
                  if (ten.isEmpty) return 'Nhập tên bánh.';
                  if (ten != sp?.title &&
                      (ten.runes.length > 22 ||
                          ten.split(RegExp(r'\s+')).length > 4)) {
                    return 'Tối đa 4 từ và 22 ký tự.';
                  }
                  return null;
                },
                onSaved: (value) => duLieu['title'] = value!.trim(),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: sp?.category ?? _danhMuc.first,
                isExpanded: true,
                dropdownColor: _mauThe,
                decoration: _oNhap('Danh mục'),
                items: [
                  for (final muc in danhMuc)
                    DropdownMenuItem(value: muc, child: Text(muc)),
                ],
                onChanged: (_) {},
                onSaved: (value) => duLieu['category'] = value,
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: sp?.price.toString(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _oNhap('Giá bán (đ)'),
                validator: (value) {
                  final gia = double.tryParse(value?.trim() ?? '');
                  return gia == null || !gia.isFinite || gia < 0
                      ? 'Nhập giá hợp lệ.'
                      : null;
                },
                onSaved: (value) =>
                    duLieu['price'] = double.parse(value!.trim()),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: sp?.description,
                minLines: 2,
                maxLines: 3,
                decoration: _oNhap('Mô tả'),
                onSaved: (value) => duLieu['description'] = value!.trim(),
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: sp?.thumbnail,
                keyboardType: TextInputType.url,
                decoration: _oNhap('Link ảnh'),
                onSaved: (value) => duLieu['thumbnail'] = value!.trim(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (sp != null)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: _mauXoa),
            onPressed: () => Navigator.pop(context, 'xoa'),
            child: const Text('Xóa bánh'),
          ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: _mauNau),
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _mauNau,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            final form = khoaForm.currentState!;
            if (!form.validate()) return;
            form.save();
            Navigator.pop(context, duLieu);
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }

  InputDecoration _oNhap(String nhan) {
    final vien = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _mauVien),
    );
    return InputDecoration(
      labelText: nhan,
      filled: true,
      fillColor: _mauNen,
      enabledBorder: vien,
      border: vien,
      focusedBorder: vien.copyWith(
        borderSide: const BorderSide(color: _mauNau),
      ),
    );
  }

  void _taiLai() {
    setState(() {
      _futureSP = getSP();
    });
  }

  Future<void> _moFormSanPham({Product? sp}) async {
    final khoaForm = GlobalKey<FormState>();
    final ketQua = await showDialog<Object>(
      context: context,
      builder: (context) => block4(context, sp, khoaForm),
    );
    if (!mounted) return;

    if (ketQua == 'xoa' && sp != null) {
      await _xacNhanXoa(sp);
      return;
    }
    if (ketQua is! Map<String, dynamic>) return;

    final anh = ketQua['thumbnail'] as String;
    ketQua['images'] = [if (anh.isNotEmpty) anh];
    if (sp == null) {
      ketQua.addAll({'discountPercentage': 0, 'rating': 5.0});
    }

    await _capNhatSanPham(
      () => sp == null ? themSP(ketQua) : suaSP(sp.id, ketQua),
      thanhCong: sp == null ? 'Đã thêm bánh.' : 'Đã lưu thay đổi.',
      thatBai: 'Không lưu được sản phẩm.',
    );
  }

  Future<void> _xacNhanXoa(Product sp) async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _mauThe,
        title: const Text('Xóa sản phẩm'),
        content: Text('Xóa “${sp.title}” khỏi danh sách?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _mauXoa,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa bánh'),
          ),
        ],
      ),
    );
    if (dongY != true || !mounted) return;

    await _capNhatSanPham(
      () => xoaSP(sp.id),
      thanhCong: 'Đã xóa bánh.',
      thatBai: 'Không xóa được sản phẩm.',
    );
  }

  Future<void> _capNhatSanPham(
    Future<void> Function() thaoTac, {
    required String thanhCong,
    required String thatBai,
  }) async {
    if (_dangCapNhat) return;
    setState(() => _dangCapNhat = true);
    var thongBao = thanhCong;
    try {
      await thaoTac();
      if (mounted) _taiLai();
    } catch (_) {
      thongBao = thatBai;
    } finally {
      if (mounted) setState(() => _dangCapNhat = false);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(thongBao)));
  }
}
