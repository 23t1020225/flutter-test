import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';
import 'package:shop_easy/data/product.dart';
import 'package:shop_easy/exercises/trang_cai_dat.dart';
import 'package:shop_easy/exercises/trang_ho_so.dart';
import 'package:shop_easy/screens/trang_don_hang_cua_toi.dart';
import 'package:shop_easy/screens/trang_gio_hang.dart';
import 'package:shop_easy/widgets/the_san_pham.dart';
import 'package:shop_easy/screens/trang_chi_tiet_san_pham.dart';

class DanhSachPage extends StatefulWidget {
  const DanhSachPage({
    super.key,
    this.trongTab = false,
    this.sanPham,
    this.onMoGioHang,
  });

  final bool trongTab;
  final Future<List<Product>>? sanPham;
  final VoidCallback? onMoGioHang;

  @override
  State<DanhSachPage> createState() {
    return _DanhSachPageState();
  }
}

class _DanhSachPageState extends State<DanhSachPage> {
  String _searchText = '';
  String _selectedCategory = 'Tất cả';

  late Future<List<Product>> _futureProducts;
  final List<String> categories = [
    'Tất cả',
    'Bánh kem',
    'Bánh ngọt',
    'Bánh mì',
    'Bánh mì phô mai',
  ];

  @override
  void initState() {
    super.initState();
    // Gọi API 1 lần duy nhất khi màn hình khởi tạo
    _futureProducts = widget.sanPham ?? getSP();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: block1(context),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: Column(
          children: [
            block2(),
            const SizedBox(height: 8),
            block3(),
            const SizedBox(height: 8),
            block4(),
          ],
        ),
      ),
      bottomNavigationBar: widget.trongTab ? null : block5(),
    );
  }

  // Block 1: Tiêu đề và giỏ hàng
  AppBar block1(BuildContext context) {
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
              onPressed: () {
                if (widget.onMoGioHang != null) {
                  widget.onMoGioHang!();
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddGioHang()),
                  );
                }
              },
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

  // Block 2: Ô tìm kiếm
  Widget block2() {
    return Column(
      children: [
        TextField(
          onChanged: (value) {
            setState(() {
              _searchText = value.toLowerCase();
            });
          },
          decoration: InputDecoration(
            hintText: 'Tìm kiếm sản phẩm...',
            prefixIcon: const Icon(Icons.search),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFF8B5E3C)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFF8B5E3C), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  // Block 3: Danh mục cuộn ngang
  Widget block3() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              label: Text(category),
              showCheckmark: false,
              selected: _selectedCategory == category,
              selectedColor: const Color(0xFF8B5E3C),
              labelStyle: TextStyle(
                color: _selectedCategory == category ? Colors.white : null,
              ),
              onSelected: (_) {
                setState(() {
                  _selectedCategory = category;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // Block 4: Lưới sản phẩm, lọc theo danh mục và từ khóa
  Widget block4() {
    return Expanded(
      child: FutureBuilder<List<Product>>(
        future: _futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _futureProducts = getSP();
                  });
                },
                child: const Text('Tải thất bại. Nhấn để thử lại'),
              ),
            );
          }

          final products = snapshot.data ?? [];
          final filteredProducts = products.where((product) {
            final matchesCategory =
                _selectedCategory == 'Tất cả' ||
                product.category == _selectedCategory;
            final matchesSearch = product.title.toLowerCase().contains(
              _searchText,
            );
            return matchesCategory && matchesSearch;
          }).toList();
          if (filteredProducts.isEmpty) {
            return const Center(child: Text('Không có sản phẩm phù hợp.'));
          }
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              childAspectRatio: 0.7,
              mainAxisSpacing: 8,
              mainAxisExtent: 148,
              crossAxisSpacing: 8,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final product = filteredProducts[index];

              return productCard(context, {
                'id': product.id,
                'name': product.title,
                'description': product.description,
                'category': product.category,
                'imageUrl': product.thumbnail,
                'icon': Icons.image_outlined,
                'images': product.images,
                'price':
                    '${product.price.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (match) => '${match[1]}.')} đ',
                'oldPrice':
                    product.discountPercentage > 0 &&
                        product.discountPercentage < 100
                    ? '${(product.price / (1 - product.discountPercentage / 100)).round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (match) => '${match[1]}.')} đ'
                    : '',
                'discount': product.discountPercentage.round(),
                'rating': product.rating,
              });
            },
          );
        },
      ),
    );
  }

  // Thẻ sản phẩm dùng chung
  Widget productCard(BuildContext context, Map<String, dynamic> product) {
    return ProductCard(
      product: product,
      onTap: () async {
        try {
          final getid = await getSPById(product['id'] as int);
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChiTietSP(product: product),
            ),
          );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lỗi khi lấy dữ liệu sản phẩm.')),
          );
        }
      },
    );
  }

  // Block 5: Thanh điều hướng dưới
  Widget block5() {
    return NavigationBar(
      indicatorColor: Colors.transparent,
      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          label: 'Trang chủ',
        ),
        NavigationDestination(
          icon: IconButton(
            tooltip: 'Danh sách sản phẩm',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddGioHang()),
              );
            },
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
          label: 'Giỏ hàng',
        ),
        NavigationDestination(
          icon: IconButton(
            tooltip: 'Cài đặt',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CaiDatScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
          label: 'Cài đặt',
        ),
      ],
    );
  }
}
