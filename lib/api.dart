import 'package:dio/dio.dart';

class Api {
  // Dùng static để mọi màn hình dùng chung 1 đối tượng Dio (giữ nguyên token đã gắn)
  static final Dio _dio = Dio(
    BaseOptions(baseUrl: 'https://dummyjson.com'),
  );

  // 1. Đăng nhập & tự động gắn token vào Header cho toàn bộ request sau
  Future<dynamic> dangNhap(String username, String password) async {
    final response = await _dio.post('/auth/login', data: {'username': username, 'password': password,},);

    // Lấy token gắn vào dio (Cách 2_ slide)
    final token = response.data['accessToken'];
    _dio.options.headers['Authorization'] = 'Bearer $token';

    return response.data;
  }

  // 2. Lấy thông tin người dùng đang đăng nhập (API bắt buộc phải có token)
  Future<dynamic> layThongTinCaNhan() async {
    final response = await _dio.get('/auth/me');
    return response.data;
  }

  // 3. Đăng xuất -> Xóa token khỏi Header
  void dangXuat() {
    _dio.options.headers.remove('Authorization');
  }

  // 4. Lấy danh sách sản phẩm
  Future<dynamic> layDanhSachSanPham() async {
    final response = await _dio.get('/products');
    return response.data['products'];
  }

  // 5. Tìm kiếm sản phẩm
  Future<dynamic> timKiem(String key) async {
    final response = await _dio.get(
      '/products/search',
      queryParameters: {'q': key, 'limit': 10},
    );
    return response.data['products'];
  }
}
