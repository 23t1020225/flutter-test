class DonHang {
  const DonHang({
    required this.id,
    required this.khachHangId,
    required this.trangThai,
    required this.ngayDat,
    required this.phiGiaoHang,
    required this.tongTien,
    required this.cacMon,
  });

  final String id;
  final String khachHangId;
  final String trangThai;
  final DateTime ngayDat;
  final int phiGiaoHang;
  final int tongTien;
  final List<MonTrongDon> cacMon;

  String get maNgan => id.length > 8 ? id.substring(0, 8).toUpperCase() : id;

  String get nhanTrangThai {
    return switch (trangThai) {
      'pending' => 'Chờ duyệt',
      'confirmed' => 'Đã duyệt',
      'rejected' => 'Đã từ chối',
      'cancelled' => 'Đã hủy',
      _ => trangThai,
    };
  }

  factory DonHang.fromJson(Map<String, dynamic> json) {
    final cacMon = json['order_items'] as List<dynamic>;
    return DonHang(
      id: json['id'] as String,
      khachHangId: json['user_id'] as String,
      trangThai: json['status'] as String,
      ngayDat: DateTime.parse(json['created_at'] as String).toLocal(),
      phiGiaoHang: (json['shipping_fee'] as num).toInt(),
      tongTien: (json['total'] as num).toInt(),
      cacMon: [
        for (final mon in cacMon)
          MonTrongDon.fromJson(mon as Map<String, dynamic>),
      ],
    );
  }
}

class MonTrongDon {
  const MonTrongDon({
    required this.ten,
    required this.soLuong,
    required this.donGia,
  });

  final String ten;
  final int soLuong;
  final int donGia;

  factory MonTrongDon.fromJson(Map<String, dynamic> json) {
    return MonTrongDon(
      ten: json['product_name'] as String,
      soLuong: (json['quantity'] as num).toInt(),
      donGia: (json['unit_price'] as num).toInt(),
    );
  }
}
