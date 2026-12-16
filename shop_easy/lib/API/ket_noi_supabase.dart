import 'package:dio/dio.dart';

// Cấu hình dùng chung cho các hàm API.
final Dio supabaseDio = Dio(
  BaseOptions(
    baseUrl: 'https://unqjxrueycsgswunxioc.supabase.co',
    headers: {'apikey': 'sb_publishable_TfnOKbxOvXYyXtDJI-FelQ_aHLm8Z3p'},
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);
