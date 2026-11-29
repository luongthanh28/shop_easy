import 'package:flutter/material.dart';
// Import file personalProfile.dart
import 'personalProfile.dart';
import 'api.dart';
import 'package:app_02/loginScreen.dart';

void main() {
  runApp(const MySetting());
}

//1. Khởi tạo ứng dụng
class MySetting extends StatefulWidget {
  const MySetting({super.key});

  @override
  State<MySetting> createState() => _MySettingState();
}

//2. Quản lý trạng thái toàn ứng dụng
class _MySettingState extends State<MySetting> {
  // Quản lý Chế độ sáng / tối ở cấp toàn ứng dụng
  ThemeMode _themeMode = ThemeMode.light;

  // Hàm nhận tín hiệu đóng mở sáng tối
  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    //che do sáng tối ảnh hưởng tới toàn bộ ứng dụng => được đặt ở widget cao nhất (material app)
    return MaterialApp(
      title: 'Màn hình Cài đặt',
      debugShowCheckedModeBanner: false,
      // Cấu hình sáng và tối
      theme: ThemeData(
        useMaterial3: true,
        //colorSchemeSeed: Colors.blue,  // phối màu cho toàn bộ ứng dụng, từ nút bấm,...
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        //colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode, // Áp dụng themeMode hiện tại

      // truyền dữ liệu cho widget con
      home: SettingsScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onThemeChanged: _toggleTheme, // khác với _toggleTheme(): thực thi ngay khi gọi
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Trạng thái cho nhóm TÀI KHOẢN
  bool _notification = true;
  bool _rememberLogin = true;

  // Giá trị được chọn cho nhóm ỨNG DỤNG
  String _selectedLanguage = 'Tiếng Việt';
  String _selectedFontSize = 'Vừa';

  // Modal BottomSheet chọn Ngôn ngữ
  void _showLanguageBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Chọn ngôn ngữ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Tiếng Việt'),
                trailing: _selectedLanguage == 'Tiếng Việt'
                    ? const Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () {
                  setState(() => _selectedLanguage = 'Tiếng Việt');
                  Navigator.pop(context); // đóng bottomsheet
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: _selectedLanguage == 'English'
                    ? const Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () {
                  setState(() => _selectedLanguage = 'English');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Modal BottomSheet chọn Cỡ chữ
  void _showFontSizeBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Chọn cỡ chữ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              ...['Nhỏ', 'Vừa', 'Lớn'].map(
                    (size) => ListTile(
                  title: Text(size),
                  trailing: _selectedFontSize == size
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    setState(() => _selectedFontSize = size);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Hộp thoại xác nhận đăng xuất
  Future<void> _showLogoutDialog() async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );
// mounted: kiểm tra state còn tồn tại hay k
    if (result == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã chọn Hủy đăng xuất')),
      );
    } else if (result == true && mounted) {
      Api().dangXuat(); // gọi api đăng xuất
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã thực hiện Đăng xuất')),
      );
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => LoginScreen()),
            (Route<dynamic> route) => false, //không giữ lại màn hình cũ nào trong Stack
      );
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Bổ sung nút quay lại ở AppBar (Nút góc trên bên trái)
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
          },
        ),
        title: const Text('Cài đặt'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Header Nhóm 1
          const Padding(
            padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
            child: Text(
              'TÀI KHOẢN',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Nhận thông báo'),
            value: _notification,
            onChanged: (bool val) => setState(() => _notification = val),
          ),
          const Divider(height: 1),

          // Switch Chế độ tối kết nối trực tiếp với MaterialApp
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Chế độ tối'),
            value: widget.isDarkMode,
            onChanged: (bool val) {
              widget.onThemeChanged(val);
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.lock_outline),
            title: const Text('Nhớ đăng nhập'),
            value: _rememberLogin,
            onChanged: (bool val) => setState(() => _rememberLogin = val),
          ),

          const SizedBox(height: 24.0),

          // Header Nhóm 2
          const Padding(
            padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
            child: Text(
              'ỨNG DỤNG',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Ngôn ngữ'),
            subtitle: Text(_selectedLanguage, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showLanguageBottomSheet,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.format_size),
            title: const Text('Cỡ chữ'),
            subtitle: Text(_selectedFontSize, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showFontSizeBottomSheet,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Về ứng dụng'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Màn hình Cài đặt Demo',
                applicationVersion: '1.0.0',
              );
            },
          ),

          const SizedBox(height: 32.0),

          // Nút Hồ sơ cá nhân
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.person_outline),
              label: const Text(
                'Hồ sơ cá nhân',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyPersonalProfile(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12.0),

          // BỔ SUNG: Nút Quay lại trang chủ
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.home),
              label: const Text(
                'Quay lại trang chủ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ),

          const SizedBox(height: 12.0),

          // Nút Đăng xuất
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              onPressed: _showLogoutDialog,
              child: const Text(
                'Đăng xuất',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
