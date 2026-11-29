import 'package:app_02/api.dart';
import 'package:app_02/forgotPasswordScreen.dart';
import 'package:flutter/material.dart';
import 'package:app_02/productListScreen.dart';
import 'package:dio/dio.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1. Controller quản lý dữ liệu nhập
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  //!!!! KHỞI TẠO API
  final _api = Api();

  // Trạng thái ẩn/hiện mật khẩu
  bool _isPasswordVisible = false;
  bool _isLoading = false; //trạng thái đang gọi API

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 2. Xử lý sự kiện đăng nhập & hiển thị SnackBar
  Future <void> _handleLogin() async{
    String username = _usernameController.text.trim();
    String password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập đầy đủ thông tin!'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = await _api.dangNhap(username, password);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đăng nhập thành công với tài khoản $username'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ProductListScreen(), //chuyển sang màn hình ds spham
        ),
      );
    }
    // lưu ý
    on DioException catch (e) {
      if (!mounted) return;
      final errorMsg =
          e.response?.data['message'] ?? 'Sai tên đăng nhập hoặc mật khẩu!';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đăng nhập thất bại: $errorMsg'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đăng nhập'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                // Đảm bảo chiều cao tối thiểu bằng màn hình để căn giữa
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon logo minh họa
                      const Icon(
                        Icons.lock_person_outlined,
                        size: 72,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Chào mừng trở lại!',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Vui lòng đăng nhập để tiếp tục",
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 32),

                      // Ô nhập Tên đăng nhập / Email
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: "Tên đăng nhập hoặc Email",
                          hintText: "nva@gmail.com",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),),
                          suffixIcon: IconButton(
                            onPressed: () => _usernameController.clear(),
                            icon: const Icon(Icons.clear),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Ô nhập Mật khẩu (có nút bật/tắt ẩn hiện mật khẩu)
                      TextField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: "Mật khẩu",
                          hintText: "••••••••",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),),
                          suffixIcon: IconButton(
                            icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off,),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                      ),

                      // Nút Quên mật khẩu (Căn phải)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            // Điều hướng tới màn hình Quên mật khẩu
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const MyForgotPasswordScreen(),
                                ),
                            );
                          },
                          child: const Text('Quên mật khẩu?'),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Nút Đăng nhập
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _isLoading ? null : _handleLogin, // thêm isloading
                          child: _isLoading
                              ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                            ),
                          )
                              : const Text(
                            "Đăng nhập",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Điều hướng sang Đăng ký
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Chưa có tài khoản? ",
                            style: TextStyle(color: Colors.grey),
                          ),
                          GestureDetector(
                            onTap: () {
                              // Điều hướng tới màn hình Đăng ký
                            },
                            child: const Text(
                              "Đăng ký ngay",
                              style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}