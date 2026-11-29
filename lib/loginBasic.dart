import 'package:app_02/productListScreen.dart';

import 'api.dart';
import 'package:flutter/material.dart';

class LoginScreenBasic extends StatefulWidget {
  const LoginScreenBasic({super.key});

  @override
  State<LoginScreenBasic> createState() => _LoginScreenBasicState();
}

class _LoginScreenBasicState extends State<LoginScreenBasic> {

  final _userController = TextEditingController();
  final _passController = TextEditingController();

  bool _isLoading = false;

  Future<void> _xuLyDangNhap() async {
    String username = _userController.text.trim();
    String password = _passController.text.trim();

    setState(() => _isLoading = true );

    try {
      final data = await Api().dangNhap(username, password);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đăng nhập thành công',)),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductListScreen(),));
    }
    catch (e) {

    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Đăng nhập'),),

      body: Padding(
          padding: const EdgeInsetsGeometry.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _userController,
                decoration: InputDecoration(
                  labelText: 'Tên đăng nhập',
                  border: OutlineInputBorder(

                  )
                ),
              )
            ],
          ),
      ),
    );
  }
}
