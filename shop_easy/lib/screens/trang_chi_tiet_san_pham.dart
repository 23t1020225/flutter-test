import 'package:flutter/material.dart';
import 'package:shop_easy/screens/trang_gio_hang.dart';

class ChiTietSP extends StatefulWidget {
  const ChiTietSP({super.key, required this.product});

  final Map<String, dynamic> product;

  @override
  State<ChiTietSP> createState() => _ChiTietSPState();
}

class _ChiTietSPState extends State<ChiTietSP> {
  static const _nenKem = Color(0xFFFFFDF9);
  static const _mauNau = Color(0xFF743E2D);
  static const _mauPhu = Color(0xFF745B4E);
  static const _vienKem = Color(0xFFEAD7C7);

  int _anhHienTai = 0;
  late final List<String> _images;
  Map<String, dynamic> get product {
    return widget.product;
  }

  @override
  void initState() {
    super.initState();
    _images = List<String>.from(product['images'] ?? []);
    if (_images.isEmpty) {
      _images.add(product['imageUrl'] as String);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints.expand(),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        block1(context),
                        if (_images.length > 1) block2(),
                        block3(),
                        block4(),
                      ],
                    ),
                  ),
                ),
                block5(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Block 1: Thanh tiêu đề và ảnh sản phẩm
  Widget block1(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: _vienKem)),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Quay lại',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 20, color: _mauNau),
              ),
              IconButton(
                tooltip: 'Yêu thích',
                onPressed: () {},
                icon: const Icon(
                  Icons.favorite_border,
                  size: 20,
                  color: _mauNau,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 272,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFF9EBDF),
            borderRadius: BorderRadius.circular(17),
          ),
          child: PageView.builder(
            itemCount: _images.length,
            onPageChanged: (index) {
              setState(() => _anhHienTai = index);
            },
            itemBuilder: (context, index) {
              return Image.network(
                _images[index],
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.image_outlined, size: 80, color: _mauPhu),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Block 2: Dấu chấm ảnh
  Widget block2() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_images.length, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(
              Icons.circle,
              size: 7,
              color: index == _anhHienTai ? _mauNau : _vienKem,
            ),
          );
        }),
      ),
    );
  }

  // Block 3: Danh mục, đánh giá, tên và giá
  Widget block3() {
    final rating = (product['rating'] as num).toDouble();
    final discount = product['discount'] as int;
    final oldPrice = product['oldPrice'] as String;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product['category'] as String,
                  style: const TextStyle(color: _mauPhu, fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.star, color: Color(0xFF946019), size: 16),
              const SizedBox(width: 4),
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(color: _mauPhu, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product['name'] as String,
            style: const TextStyle(
              color: Color(0xFF342019),
              fontFamily: 'Georgia',
              fontFamilyFallback: ['serif'],
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                product['price'] as String,
                style: const TextStyle(
                  color: _mauNau,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (oldPrice.isNotEmpty)
                Text(
                  oldPrice,
                  style: const TextStyle(
                    color: _mauPhu,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (discount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE8DF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '−$discount%',
                    style: const TextStyle(
                      color: Color(0xFF9E302A),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Block 4: Mô tả sản phẩm
  Widget block4() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, color: _vienKem),
          const SizedBox(height: 10),
          const Text(
            'Mô tả',
            style: TextStyle(color: _mauNau, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            product['description'] as String? ?? '',
            style: const TextStyle(color: _mauPhu, height: 1.5),
          ),
        ],
      ),
    );
  }

  // Block 5: Hai nút cố định phía dưới
  Widget block5(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _vienKem)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: _mauNau,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        AddGioHang(productId: product['id'] as int),
                  ),
                );
              },
              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
              label: const Text('Thêm vào giỏ', textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: _mauNau),
                ),
                backgroundColor: _nenKem,
                foregroundColor: _mauNau,
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã chọn mua ngay')),
                );
              },
              child: const Text('Mua ngay', textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}
