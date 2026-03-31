class UserModel {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String gender;
  final String image;
  final String accessToken;
  final String phone;
  final int age;
  final String birthDate;
  final String university;
  final String bloodGroup;
  final double height;
  final double weight;
  final String eyeColor;
  final String hairColor;
  final String ip;
  final String role;
  final String companyName;
  final String companyTitle;
  final String addressCity;
  final String addressState;
  final String addressCountry;
  final String addressFull;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.image,
    required this.accessToken,
    this.phone = '',
    this.age = 0,
    this.birthDate = '',
    this.university = '',
    this.bloodGroup = '',
    this.height = 0,
    this.weight = 0,
    this.eyeColor = '',
    this.hairColor = '',
    this.ip = '',
    this.role = '',
    this.companyName = '',
    this.companyTitle = '',
    this.addressCity = '',
    this.addressState = '',
    this.addressCountry = '',
    this.addressFull = '',
  });

  /// Parse từ response login (ít field)
  factory UserModel.fromLoginJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      image: json['image'] ?? '',
      accessToken: json['accessToken'] ?? '',
    );
  }

  /// Parse từ response profile (đầy đủ field)
  factory UserModel.fromProfileJson(
    Map<String, dynamic> json,
    String token,
  ) {
    final address = json['address'] as Map<String, dynamic>? ?? {};
    final company = json['company'] as Map<String, dynamic>? ?? {};
    final hair = json['hair'] as Map<String, dynamic>? ?? {};

    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      image: json['image'] ?? '',
      accessToken: token,
      phone: json['phone'] ?? '',
      age: _toInt(json['age']),
      birthDate: json['birthDate'] ?? '',
      university: json['university'] ?? '',
      bloodGroup: json['bloodGroup'] ?? '',
      height: _toDouble(json['height']),
      weight: _toDouble(json['weight']),
      eyeColor: json['eyeColor'] ?? '',
      hairColor: hair['color'] ?? '',
      ip: json['ip'] ?? '',
      role: json['role'] ?? '',
      companyName: company['name'] ?? '',
      companyTitle: company['title'] ?? '',
      addressCity: address['city'] ?? '',
      addressState: address['state'] ?? '',
      addressCountry: address['country'] ?? '',
      addressFull: _buildAddress(address),
    );
  }

  String get fullName => '$firstName $lastName';

  String get genderVi {
    switch (gender.toLowerCase()) {
      case 'male':
        return 'Nam';
      case 'female':
        return 'Nữ';
      default:
        return gender;
    }
  }

  static String _buildAddress(Map<String, dynamic> addr) {
    final parts = <String>[];
    if (addr['address'] != null && addr['address'].toString().isNotEmpty) {
      parts.add(addr['address'].toString());
    }
    if (addr['city'] != null && addr['city'].toString().isNotEmpty) {
      parts.add(addr['city'].toString());
    }
    if (addr['state'] != null && addr['state'].toString().isNotEmpty) {
      parts.add(addr['state'].toString());
    }
    if (addr['country'] != null && addr['country'].toString().isNotEmpty) {
      parts.add(addr['country'].toString());
    }
    return parts.join(', ');
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}