import 'package:dio/dio.dart';
import 'package:shop_easy/API/ket_noi_supabase.dart';
import 'package:shop_easy/API/api_admin.dart' show kiemTraAdmin;
import 'package:shop_easy/data/Users.dart';
import 'package:shop_easy/data/don_hang.dart';
import 'package:shop_easy/data/product.dart';

({Users taiKhoan, bool laAdmin})? _phienDangNhap;

Users? get taiKhoanDangNhap => _phienDangNhap?.taiKhoan;
bool get laQuanTriVien => _phienDangNhap?.laAdmin ?? false;

Future<bool> guidata1(String email, String password) async {
  dangXuat();
  final response = await supabaseDio.post<Map<String, dynamic>>(
    '/auth/v1/token',
    queryParameters: {'grant_type': 'password'},
    data: {'email': email.trim(), 'password': password},
  );

  final accessToken = response.data?['access_token'];
  final user = response.data?['user'];
  final userId = user is Map ? user['id'] : null;
  if (user is! Map ||
      userId is! String ||
      accessToken is! String ||
      accessToken.isEmpty) {
    throw Exception('Đăng nhập thất bại.');
  }

  final authorization = 'Bearer $accessToken';
  final laAdmin = await kiemTraAdmin(userId, authorization);
  final thongTin = user['user_metadata'];
  final ten = thongTin is Map
      ? thongTin['full_name'] ?? thongTin['name']
      : null;
  final emailTaiKhoan = user['email'];
  supabaseDio.options.headers['Authorization'] = authorization;
  _phienDangNhap = (
    taiKhoan: Users.fromJson({
      'id': userId,
      'email': emailTaiKhoan is String ? emailTaiKhoan : email.trim(),
      'first_name': ten is String ? ten : '',
    }),
    laAdmin: laAdmin,
  );
  return laAdmin;
}

void dangXuat() {
  supabaseDio.options.headers.remove('Authorization');
  _phienDangNhap = null;
}

Future<List<Product>> getSP() async {
  final response = await supabaseDio.get('/rest/v1/products');
  final List products = response.data;
  return products.map((json) => Product.fromJson(json)).toList();
}

Future<Product> getSPById(int id) async {
  final response = await supabaseDio.get('/rest/v1/products?id=eq.$id');
  final List products = response.data;
  if (products.isEmpty) {
    throw Exception('Không tìm thấy sản phẩm.');
  }
  return Product.fromJson(products.first);
}

Future<Users> getProfile() async {
  final taiKhoan = taiKhoanDangNhap;
  if (taiKhoan == null) throw StateError('Bạn chưa đăng nhập.');

  final response = await supabaseDio.get<List<dynamic>>(
    '/rest/v1/profiles',
    queryParameters: {'id': 'eq.${taiKhoan.id}', 'limit': 1},
  );
  final profiles = response.data ?? [];

  if (profiles.isEmpty) return taiKhoan;

  final duLieu = profiles.first as Map<String, dynamic>;
  final hoTen = '${duLieu['first_name'] ?? ''} ${duLieu['last_name'] ?? ''}';
  return Users.fromJson({
    ...duLieu,
    'email': taiKhoan.email,
    if (hoTen.trim().isEmpty) 'first_name': taiKhoan.firstName,
  });
}

Future<bool> dangKy(String email, String matKhau) async {
  final response = await supabaseDio.post<Map<String, dynamic>>(
    '/auth/v1/signup',
    data: {'email': email.trim(), 'password': matKhau},
  );
  final accessToken = response.data?['access_token'] as String?;
  return accessToken == null || accessToken.isEmpty;
}

Future<void> datHang(
  List<Map<String, int>> items, {
  required String maYeuCau,
  required int tongTien,
}) async {
  await supabaseDio.post(
    '/rest/v1/rpc/create_order',
    data: {
      'p_items': items,
      'p_request_id': maYeuCau,
      'p_expected_total': tongTien,
    },
  );
}

Future<List<DonHang>> layDonHangCuaToi() async {
  final uid = taiKhoanDangNhap?.id;
  if (uid == null) throw StateError('Bạn cần đăng nhập để xem đơn hàng.');
  return layDanhSachDonHang(idKhachHang: uid);
}

Future<List<DonHang>> layDanhSachDonHang({required String? idKhachHang}) async {
  const soDonMoiLuot = 100;
  final danhSach = <DonHang>[];
  final authorization = supabaseDio.options.headers['Authorization'];
  final options = Options(
    headers: {if (authorization != null) 'Authorization': authorization},
  );

  while (true) {
    final response = await supabaseDio.get<List<dynamic>>(
      '/rest/v1/orders',
      queryParameters: {
        'select':
            'id,user_id,status,created_at,shipping_fee,total,'
            'order_items(product_name,quantity,unit_price)',
        if (idKhachHang != null) 'user_id': 'eq.$idKhachHang',
        'order': 'created_at.desc,id.desc',
        'limit': soDonMoiLuot,
        'offset': danhSach.length,
      },
      options: options,
    );
    final cacDon = response.data ?? [];
    danhSach.addAll(
      cacDon.map((don) => DonHang.fromJson(don as Map<String, dynamic>)),
    );
    if (cacDon.length < soDonMoiLuot) return danhSach;
  }
}
