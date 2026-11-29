import 'package:app_02/api.dart';
import 'package:app_02/user.dart';
import 'package:flutter/material.dart';
import 'package:app_02/loginScreen.dart';

class MyPersonalProfile extends StatefulWidget {
  const MyPersonalProfile({super.key});

  @override
  State<MyPersonalProfile> createState() => _MyPersonalProfileState();
}

class _MyPersonalProfileState extends State<MyPersonalProfile> {
  final _api = Api();

  User? _user;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _taiThongTinCaNhan();
  }

  Future<void> _taiThongTinCaNhan() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userData = await _api.layThongTinCaNhan();
      if (!mounted) return;
      setState(() {
        _user = User.fromJson(userData); // chuyển đổi dữ liệu
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không thể tải thông tin hồ sơ: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('Thẻ hồ sơ cá nhân'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      // toán tử 3 ngôi, xử lý 3 trạng thái
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())  // hiển thị vòng xoay chính giữa màn hình
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _taiThongTinCaNhan,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      )
          : Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                block1(), // Ảnh bìa và ảnh đại diện từ API
                const SizedBox(height: 48),
                block2(), // Họ tên và username
                const SizedBox(height: 20),
                block3(), // 3 cột thông tin ngắn
                const SizedBox(height: 16),
                const Divider(height: 1),
                contactInfoBlock(), // Email, SĐT, Địa chỉ
                const Divider(height: 1),
                block4(), // 2 nút bấm đáy thẻ
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Ảnh bìa, ảnh đại diện
  Widget block1() {
    final hasAvatar = _user != null && _user!.image.isNotEmpty;

    return Stack(
      clipBehavior: Clip.none, // cho phep cac widget đè lên nhau
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          height: 120,
          decoration: const BoxDecoration(
            color: Color(0xFF9074DC),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
        ),
        // 2 vòng tròn lồng nhau (vòng ngoài làm viền màu trắng)
        Positioned(
          bottom: -40,
          child: CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF9074DC),
              backgroundImage: hasAvatar ? NetworkImage(_user!.image) : null,
              child: !hasAvatar
                  ? const Icon(Icons.person, size: 40, color: Colors.white)
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  // Họ tên, username
  Widget block2() {
    return Column(
      children: [
        // toán tử ! : khẳng định ko null
        // nếu fullname rỗng thì trả về chữ người dùng
        Text(
          _user!.fullName.isNotEmpty ? _user!.fullName : 'Người dùng',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '@${_user!.username}',  // ${}: cho phép đưa giá trị  vào trong chuỗi.
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      ],
    );
  }

  // Ba cột thông tin cơ bản chia đều chiều ngang
  Widget block3() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          statColumn(_user!.role.toUpperCase(), 'Vai trò'),
          statColumn(
            _user!.gender.isNotEmpty ? _user!.gender : '---',
            'Giới tính',
          ),
          statColumn(
            _user!.birthDate.isNotEmpty ? _user!.birthDate : '---',
            'Ngày sinh',
          ),
        ],
      ),
    );
  }

  // Khối thông tin liên hệ chi tiết
  Widget contactInfoBlock() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      child: Column(
        children: [
          _infoRow(Icons.email_outlined, _user!.email),
          const SizedBox(height: 10),
          _infoRow(Icons.phone_outlined, _user!.phone),
          const SizedBox(height: 10),
          _infoRow(
            Icons.location_on_outlined,
            _user!.address.isNotEmpty ? _user!.address : 'Chưa cập nhật địa chỉ',
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF9074DC)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Hai nút ở đáy thẻ theo tỉ lệ 3:2
  Widget block4() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: ElevatedButton(
              onPressed: _taiThongTinCaNhan,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9074DC),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Làm mới hồ sơ'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: OutlinedButton(
              onPressed: () {
                _api.dangXuat();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã đăng xuất tài khoản')),
                );
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => LoginScreen(),),
                  (Route<dynamic> route) => false,
                );
              },
              
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Đăng xuất'),
            ),
          ),
        ],
      ),
    );
  }

  Widget statColumn(String number, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
