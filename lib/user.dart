class User {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String phone;
  final String gender;
  final String birthDate;
  final String image;
  final String address;
  final String role;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.phone,
    required this.gender,
    required this.birthDate,
    required this.image,
    required this.address,
    required this.role,
  });

  // Getter gộp sẵn họ và tên
  String get fullName => '$firstName $lastName'.trim();

  factory User.fromJson(Map<String, dynamic> json) {
    // Xử lý address (dù API trả về dạng Object lồng nhau hay String đều đọc được)
    String parsedAddress = '';
    if (json['address'] is Map) {
      final addrMap = json['address'] as Map<String, dynamic>;
      final street = addrMap['address'] ?? '';
      final city = addrMap['city'] ?? '';
      parsedAddress =
          [street, city].where((s) => s.toString().isNotEmpty).join(', ');
    } else if (json['address'] is String) {
      parsedAddress = json['address'];
    }

    return User(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      gender: json['gender'] ?? '',
      birthDate: json['birthDate'] ?? '',
      image: json['image'] ?? '',
      address: parsedAddress,
      role: json['role'] ?? 'user',
    );
  }
}