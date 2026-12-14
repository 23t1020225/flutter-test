import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shop_easy/API/api.dart';
import 'package:shop_easy/exercises/trang_ho_so.dart';

class AddGioHang extends StatefulWidget {
  const AddGioHang({super.key, this.productId, this.onTiepTucMuaSam});
  final int? productId;
  final VoidCallback? onTiepTucMuaSam;
  static final soLuongGioHang = ValueNotifier<int>(0);

  @override
  State<AddGioHang> createState() => _AddGioHangState();
}

class _AddGioHangState extends State<AddGioHang> {
  static const mauChinh = Color(0xFF6F3829);
  static final _dangThanhToan = ValueNotifier(false);
  static ({String gio, String ma})? _yeuCauDatHang;
  // Danh sách sản phẩm trong giỏ (static để giữ dữ liệu khi chuyển trang)
  static final List products = [];
  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _addProduct();
    }
  }

  // Gọi API lấy sản phẩm và thêm vào giỏ
  Future<void> _addProduct() async {
    try {
      final p = await getSPById(widget.productId!);
      if (!mounted) return;

      setState(() {
        final index = products.indexWhere((item) => item['id'] == p.id);
        if (index >= 0) {
          products[index]['quantity']++;
        } else {
          products.add({
            'id': p.id,
            'name': p.title,
            'price': p.price.round(),
            'quantity': 1,
            'imageUrl': p.thumbnail,
          });
        }
      });
      AddGioHang.soLuongGioHang.value = totalQuantity;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Không tải được sản phẩm.')));
    }
  }

  Future<void> _thanhToan() async {
    if (_dangThanhToan.value || products.isEmpty) return;
    _dangThanhToan.value = true;

    try {
      final soLuongDat = Map<Object, int>.identity();
      final items = products.map((p) {
        final soLuong = p['quantity'] as int;
        soLuongDat[p] = soLuong;
        return {
          'product_id': p['id'] as int,
          'quantity': soLuong,
        };
      }).toList();

      final tongTien = subtotal + shipping;
      final gio = jsonEncode([items, tongTien]);
      if (_yeuCauDatHang?.gio != gio) {
        final random = Random.secure();
        final ma = List.generate(
          16,
          (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join();
        _yeuCauDatHang = (gio: gio, ma: ma);
      }

      await datHang(items, maYeuCau: _yeuCauDatHang!.ma, tongTien: tongTien);

      _yeuCauDatHang = null;
      // Giữ lại các món được thêm vào giỏ trong lúc đang lưu đơn.
      products.removeWhere((p) {
        final conLai = (p['quantity'] as int) - (soLuongDat[p] ?? 0);
        p['quantity'] = conLai;
        return conLai <= 0;
      });
      AddGioHang.soLuongGioHang.value = totalQuantity;

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đặt hàng thành công!')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đặt hàng thất bại. Vui lòng thử lại.')),
      );
    } finally {
      _dangThanhToan.value = false;
    }
  }

  // Tính tổng số lượng sản phẩm
  int get totalQuantity {
    int count = 0;
    for (final p in products) {
      count += p['quantity'] as int;
    }
    return count;
  }

  // Tính tiền tạm tính
  int get subtotal {
    int total = 0;
    for (final p in products) {
      total += (p['price'] as int) * (p['quantity'] as int);
    }
    return total;
  }

  // Tính phí ship: >= 500k thì miễn phí, ngược lại 30k
  int get shipping {
    if (products.isEmpty || subtotal >= 500000) return 0;
    return 30000;
  }

  // Định dạng tiền: 500000 -> 500.000 đ
  String formatMoney(int value) {
    final s = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]}.',
    );
    return '$s đ';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _dangThanhToan,
      builder: (context, child) => Scaffold(
        appBar: block0(context),
        body: products.isEmpty
            ? block4()
            : Column(
                children: [
                  block1(),
                  Expanded(child: block2()),
                ],
              ),
        bottomNavigationBar: products.isEmpty ? null : block3(),
      ),
    );
  }

  // Block 0: AppBar đồng bộ
  AppBar block0(BuildContext context) {
    return AppBar(
      title: const Text('ShopEasy'),
      automaticallyImplyLeading: widget.onTiepTucMuaSam == null,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Badge(
            label: Text('$totalQuantity'),
            child: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 243, 230, 215),
                foregroundColor: const Color(0xFF594130),
              ),
              tooltip: 'Giỏ hàng',
              onPressed:
                  () {}, // Đang ở trang giỏ hàng nên không cần chuyển nữa
              icon: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 243, 230, 215),
            foregroundColor: const Color(0xFF594130),
          ),
          tooltip: 'Tài khoản',
          icon: const Icon(Icons.person_outline),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Myin4()),
            );
          },
        ),
      ],
    );
  }

  // Block 1: Tiêu đề và thanh tiến độ miễn phí giao hàng
  Widget block1() {
    final conThieu = 500000 - subtotal;
    double progress = subtotal / 500000;
    if (progress > 1) progress = 1;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Giỏ hàng',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              Text(
                '$totalQuantity sản phẩm',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conThieu > 0
                      ? 'Thêm ${formatMoney(conThieu)} để được miễn phí giao hàng'
                      : 'Đơn hàng được miễn phí giao hàng!',
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress, color: Colors.green),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Block 2: Danh sách sản phẩm trong giỏ
  Widget block2() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final p = products[index];
        final price = p['price'] as int;
        final quantity = p['quantity'] as int;
        final card = Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    p['imageUrl'],
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.image, size: 70),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p['name'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.grey,
                            ),
                            onPressed: () => setState(() => products.remove(p)),
                          ),
                        ],
                      ),
                      Text(
                        formatMoney(price),
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                color: mauChinh,
                                onPressed: quantity > 1
                                    ? () => setState(() => p['quantity']--)
                                    : null,
                              ),
                              Text('$quantity'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                color: mauChinh,
                                onPressed: () =>
                                    setState(() => p['quantity']++),
                              ),
                            ],
                          ),
                          Text(
                            formatMoney(price * quantity),
                            style: const TextStyle(
                              color: mauChinh,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        return Dismissible(
          key: ValueKey(p['id']),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.only(right: 20),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => setState(() => products.remove(p)),
          child: card,
        );
      },
    );
  }

  // Block 3: Khung tổng tiền và nút thanh toán
  Widget block3() {
    final total = subtotal + shipping;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('Tạm tính'), Text(formatMoney(subtotal))],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Phí giao hàng'),
                Text(
                  shipping == 0 ? 'Miễn phí' : formatMoney(shipping),
                  style: TextStyle(
                    color: shipping == 0 ? Colors.green : Colors.black,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tổng cộng',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  formatMoney(total),
                  style: const TextStyle(
                    color: mauChinh,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: mauChinh),
                onPressed: _dangThanhToan.value ? null : _thanhToan,
                child: const Text('Thanh toán'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Block 4: Giao diện khi giỏ hàng trống
  Widget block4() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 60, color: mauChinh),
          const SizedBox(height: 12),
          const Text('Giỏ hàng của bạn đang trống'),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: mauChinh),
            onPressed: widget.onTiepTucMuaSam ?? () => Navigator.pop(context),
            child: const Text('Tiếp tục mua sắm'),
          ),
        ],
      ),
    );
  }
}
