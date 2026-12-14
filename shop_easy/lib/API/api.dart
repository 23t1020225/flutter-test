import 'package:dio/dio.dart';
import 'package:shop_easy/data/Users.dart';
import 'package:shop_easy/data/product.dart';

// Cấu hình dùng chung cho các hàm API.
final Dio _supabaseDio = Dio(
  BaseOptions(
    baseUrl: 'https://unqjxrueycsgswunxioc.supabase.co',
    headers: {'apikey': 'sb_publishable_TfnOKbxOvXYyXtDJI-FelQ_aHLm8Z3p'},
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

Future<void> guidata1(String email, String password) async {
  dangXuat();
  final response = await _supabaseDio.post<Map<String, dynamic>>(
    '/auth/v1/token',
    queryParameters: {'grant_type': 'password'},
    data: {'email': email.trim(), 'password': password},
  );

  final accessToken = response.data?['access_token'];
  if (accessToken is! String || accessToken.isEmpty) {
    throw Exception('Đăng nhập thất bại.');
  }

  _supabaseDio.options.headers['Authorization'] = 'Bearer $accessToken';
}

void dangXuat() {
  _supabaseDio.options.headers.remove('Authorization');
}

Future<List<Product>> getSP() async {
  final response = await _supabaseDio.get('/rest/v1/products');
  final List products = response.data;
  return products.map((json) => Product.fromJson(json)).toList();
}

Future<Product> getSPById(int id) async {
  final response = await _supabaseDio.get('/rest/v1/products?id=eq.$id');
  final List products = response.data;
  if (products.isEmpty) {
    throw Exception('Không tìm thấy sản phẩm.');
  }
  return Product.fromJson(products.first);
}

Future<Users> getProfile() async {
  final response = await _supabaseDio.get<List<dynamic>>('/rest/v1/profiles');
  final profiles = response.data ?? [];

  if (profiles.isEmpty) {
    throw Exception('Chưa có hồ sơ.');
  }

  return Users.fromJson(profiles.first as Map<String, dynamic>);
}

Future<bool> dangKy(String email, String matKhau) async {
  final response = await _supabaseDio.post<Map<String, dynamic>>(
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
  await _supabaseDio.post(
    '/rest/v1/rpc/create_order',
    data: {
      'p_items': items,
      'p_request_id': maYeuCau,
      'p_expected_total': tongTien,
    },
  );
}
