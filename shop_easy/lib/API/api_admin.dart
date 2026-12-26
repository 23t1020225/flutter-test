import 'package:dio/dio.dart';
import 'package:shop_easy/API/ket_noi_supabase.dart';

Future<bool> kiemTraAdmin(String userId) async {
  try {
    final response = await supabaseDio.get<List<dynamic>>(
      '/rest/v1/admin_users',
      queryParameters: {'select': 'user_id', 'user_id': 'eq.$userId'},
    );
    return (response.data ?? []).isNotEmpty;
  } on DioException {
    return false;
  }
}

Future<void> themSP(Map<String, dynamic> duLieu) async {
  await supabaseDio.post('/rest/v1/products', data: duLieu);
}

Future<void> suaSP(int id, Map<String, dynamic> duLieu) async {
  await supabaseDio.patch(
    '/rest/v1/products',
    queryParameters: {'id': 'eq.$id'},
    data: duLieu,
  );
}

Future<void> xoaSP(int id) async {
  await supabaseDio.delete(
    '/rest/v1/products',
    queryParameters: {'id': 'eq.$id'},
  );
}

Future<bool> capNhatTrangThaiDon(String id, {required bool duyet}) async {
  final response = await supabaseDio.patch<List<dynamic>>(
    '/rest/v1/orders',
    queryParameters: {'id': 'eq.$id', 'status': 'eq.pending', 'select': 'id'},
    data: {'status': duyet ? 'confirmed' : 'rejected'},
    options: Options(headers: {'Prefer': 'return=representation'}),
  );
  return response.data?.isNotEmpty ?? false;
}

Future<List<dynamic>> layTaiKhoan() async {
  final response = await supabaseDio.post(
    '/rest/v1/rpc/lay_tai_khoan',
  );

  return response.data;
}
