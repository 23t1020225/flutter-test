import 'package:dio/dio.dart';
import 'package:shop_easy/data/Users.dart';
import 'package:shop_easy/data/product.dart';

// DummyJSON phục vụ đăng nhập và hồ sơ.
final Dio _dio = Dio(
  BaseOptions(
    baseUrl: 'https://dummyjson.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

// Supabase phục vụ danh mục bánh.
final Dio _supabaseDio = Dio(
  BaseOptions(
    baseUrl: 'https://unqjxrueycsgswunxioc.supabase.co/rest/v1',
    headers: {
      'apikey': 'sb_publishable_TfnOKbxOvXYyXtDJI-FelQ_aHLm8Z3p',
    },
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

Future<void> guidata1(String username, String password) async {
  final response = await _dio.post(
    '/auth/login',
    data: {'username': username, 'password': password},
  );
  if (response.statusCode == 200) {
    final accessToken = response.data['accessToken'] as String;
    _dio.options.headers['Authorization'] = 'Bearer $accessToken';
    return;
  }
  throw Exception('Đăng nhập thất bại.');
}

Future<List<Product>> getSP() async {
  final response = await _supabaseDio.get<List<dynamic>>(
    '/products',
    queryParameters: {
      'category': 'in.("Bánh kem","Bánh ngọt","Bánh mì")',
      'order': 'id.asc',
    },
  );
  final products = response.data!.cast<Map<String, dynamic>>();
  return products.map(Product.fromJson).toList();
}

Future<Product> getSPById(int id) async {
  final response = await _supabaseDio.get<List<dynamic>>(
    '/products',
    queryParameters: {'id': 'eq.$id'},
  );
  final products = response.data!.cast<Map<String, dynamic>>();
  if (products.isEmpty) {
    throw Exception('Không tìm thấy sản phẩm.');
  }
  return Product.fromJson(products.single);
}

Future<Users> getProfile() async {
  final response = await _dio.get('/auth/me');

  if (response.statusCode == 200) {
    return Users.fromJson(response.data);
  }

  throw Exception('Không tải được hồ sơ.');
}
