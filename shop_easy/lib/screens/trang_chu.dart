import 'package:flutter/material.dart';
import 'package:shop_easy/admin/trang_dasboard.dart';
import 'package:shop_easy/data/product.dart';
import 'package:shop_easy/exercises/trang_cai_dat.dart';
import 'package:shop_easy/exercises/trang_ho_so.dart';
import 'package:shop_easy/screens/trang_danh_sach_san_pham.dart';
import 'package:shop_easy/screens/trang_don_hang_cua_toi.dart';
import 'package:shop_easy/screens/trang_gio_hang.dart';

class TrangChuPage extends StatefulWidget {
  const TrangChuPage({
    super.key,
    required this.sanPham,
    required this.onChonDanhMuc,
    this.laAdmin = false,
  });

  final Future<List<Product>> sanPham;
  final ValueChanged<String> onChonDanhMuc;
  final bool laAdmin;

  @override
  State<TrangChuPage> createState() => _TrangChuPageState();
}

class _TrangChuPageState extends State<TrangChuPage> {
  static const _mauNau = Color(0xFF743E2D);
  static const _mauVien = Color(0xFFEAD7C7);
  static const _mauKem = Color(0xFFFFFDF9);

  int _tab = 0;
  List<Product> products = [];

  final List danhMuc = const [
    {'ten': 'Bánh mì', 'moTa': 'Phô mai, bơ tỏi'},
    {'ten': 'Bánh ngọt', 'moTa': 'Socola, caramel'},
    {'ten': 'Bánh kem', 'moTa': 'Vị socola và xoài'},
  ];

  @override
  void initState() {
    super.initState();
    widget.sanPham.then<void>((ds) {
      if (!mounted) return;
      setState(() {
        products = ds;
      });
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _tab == 0 ? block0(context) : null,
      body: IndexedStack(
        index: _tab,
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            children: [
              block1(),
              const SizedBox(height: 16),
              block2(context),
              const SizedBox(height: 16),
              block3(context),
            ],
          ),
          DanhSachPage(
            trongTab: true,
            sanPham: widget.sanPham,
            onMoGioHang: () => _doiTab(2),
          ),
          if (_tab == 2)
            AddGioHang(onTiepTucMuaSam: () => _doiTab(1))
          else
            const SizedBox.shrink(),
          CaiDatScreen(trongTab: true, laAdmin: widget.laAdmin),
          if (widget.laAdmin)
            TrangQuanTriPage(sanPhamBanDau: widget.sanPham),
        ],
      ),
      bottomNavigationBar: block4(),
    );
  }

  // Block 0: AppBar
  AppBar block0(BuildContext context) {
    return AppBar(
      title: Row(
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
      automaticallyImplyLeading: false,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Badge(
            label: ValueListenableBuilder<int>(
              valueListenable: AddGioHang.soLuongGioHang,
              builder: (context, soLuong, child) => Text('$soLuong'),
            ),
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 243, 230, 215),
                foregroundColor: const Color(0xFF594130),
              ),
              tooltip: 'Giỏ hàng',
              onPressed: () => _doiTab(2),
              icon: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 243, 230, 215),
            foregroundColor: const Color(0xFF594130),
          ),
          tooltip: 'lịch sử đơn hàng',
          icon: const Icon(Icons.receipt_long_outlined),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TrangDonHangCuaToi()),
            );
          },
        ),
      ],
    );
  }

  // Block 1: Banner mở đầu và nút xem sản phẩm
  Widget block1() {
    final anh = products
        .where((sp) => sp.title.toLowerCase().contains('su kem dâu'))
        .firstOrNull
        ?.thumbnail;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 220,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (anh != null)
              Image.network(anh, fit: BoxFit.cover)
            else
              Container(color: _mauNau),
            Container(color: Colors.black38),
            Positioned(
              left: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ghé tiệm\nbánh',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _mauKem,
                      foregroundColor: _mauNau,
                    ),
                    onPressed: () {
                      widget.onChonDanhMuc('Tất cả');
                      _doiTab(1);
                    },
                    child: const Text('Xem sản phẩm'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Block 2: Tiêu đề và danh mục bánh
  Widget block2(BuildContext context) {
    final tieuDe = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Các loại bánh', style: tieuDe),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: danhMuc.map((muc) {
            final ten = muc['ten']!;
            final moTa = muc['moTa']!;
            final anh = products
                .where((sp) => sp.category == ten)
                .firstOrNull
                ?.thumbnail;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    widget.onChonDanhMuc(ten);
                  },
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: anh != null
                              ? Image.network(anh, fit: BoxFit.cover)
                              : Container(color: _mauVien),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ten,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        moTa,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // Block 3: Tiêu đề, chứng nhận và nguyên liệu nổi bật
  Widget block3(BuildContext context) {
    final tieuDe = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);

    Widget dongThongTin(String nhan, String giaTri) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(nhan)),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: Text(giaTri, textAlign: TextAlign.end)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 16, color: _mauVien),
        const SizedBox(height: 8),
        Text('Chứng nhận & chất lượng', style: tieuDe),
        const SizedBox(height: 10),
        Card(
          color: _mauKem,
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: _mauVien),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.workspace_premium_outlined,
                    color: _mauNau,
                  ),
                  title: Text('Chứng nhận an toàn thực phẩm'),
                  subtitle: Text('Mẫu minh họa'),
                ),
                dongThongTin('Đơn vị cấp', 'Đơn vị minh họa Shop Easy'),
                dongThongTin('Số chứng nhận', 'DEMO-ATTP-001'),
                dongThongTin('Hiệu lực', '01/12/2026 – 30/11/2027'),
                const Divider(height: 24, color: _mauVien),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.grass_outlined, color: _mauNau),
                  title: Text('Nguyên liệu nổi bật'),
                ),
                const Text(
                  '• Bánh mì phô mai bơ tỏi có phô mai, bơ tỏi và mùi tây.',
                ),
                const SizedBox(height: 5),
                const Text('• Brownie caramel muối có lớp caramel muối.'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Block 4: Thanh điều hướng dùng chung.
  Widget block4() {
    const mauTab = WidgetStateProperty<Color?>.fromMap({
      WidgetState.disabled: null,
      WidgetState.selected: _mauNau,
      WidgetState.any: Color(0xFF68564E),
    });
    final kieuChuTab = Theme.of(context).textTheme.labelMedium;

    return NavigationBarTheme(
      data: NavigationBarThemeData(
        iconTheme: WidgetStateProperty.resolveWith((trangThai) {
          final mau = mauTab.resolve(trangThai);
          return mau == null ? null : IconThemeData(color: mau);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((trangThai) {
          final mau = mauTab.resolve(trangThai);
          return mau == null ? null : kieuChuTab?.copyWith(color: mau);
        }),
      ),
      child: NavigationBar(
        backgroundColor: const Color(0xFFFFFDFA),
        indicatorColor: const Color(0xFFF3E6D7),
        selectedIndex: _tab,
        onDestinationSelected: _doiTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Trang chủ',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            label: 'Sản phẩm',
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Giỏ hàng',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Cài đặt',
          ),
          if (widget.laAdmin)
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              label: 'Quản trị',
            ),
        ],
      ),
    );
  }

  void _doiTab(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _tab = index);
  }
}
