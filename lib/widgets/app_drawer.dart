import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../screens/login_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class AppDrawer extends StatelessWidget {
  Future<void> _openGithub() async {
  final uri = Uri.parse('https://github.com/22t1020157/Weather-App');

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
  final UserModel user;

  const AppDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // ===== HEADER =====
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            currentAccountPicture: CircleAvatar(
              radius: 36,
              backgroundColor: Colors.white,
              backgroundImage: user.image.isNotEmpty
                  ? NetworkImage(user.image)
                  : null,
              onBackgroundImageError: (_, __) {},
              child: user.image.isEmpty
                  ? Text(
                      user.firstName.isNotEmpty
                          ? user.firstName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1565C0),
                      ),
                    )
                  : null,
            ),
            accountName: Text(
              user.fullName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            accountEmail: Text(
              '@${user.username}',
              style: const TextStyle(fontSize: 14),
            ),
          ),

          // ===== NỘI DUNG =====
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // ===== THÔNG TIN SINH VIÊN =====
                _sectionTitle(
                    context, Icons.school_rounded, 'Thông tin sinh viên'),
                _infoTile(Icons.person, 'Họ tên', 'Lê Thành Huy'),
                _infoTile(Icons.badge, 'MSV', '22T1020157'),
                _infoTile(Icons.class_rounded, 'Lớp', 'CNTT K46L'),
                _infoTile(Icons.apartment, 'Khoa', 'Công nghệ thông tin'),
                _infoTile(Icons.account_balance, 'Trường', 'Đại học Khoa Học Huế'),

                const Divider(height: 24),

                // ===== THÔNG TIN TÀI KHOẢN =====
                _sectionTitle(
                    context, Icons.person_rounded, 'Thông tin tài khoản'),
                _infoTile(Icons.perm_identity, 'User ID', '${user.id}'),
                _infoTile(Icons.alternate_email, 'Username', user.username),
                _infoTile(Icons.email_outlined, 'Email', user.email),
                _infoTile(Icons.phone_outlined, 'SĐT', user.phone),
                _infoTile(Icons.cake_outlined, 'Ngày sinh', user.birthDate),
                _infoTile(
                    Icons.numbers, 'Tuổi', user.age > 0 ? '${user.age}' : ''),
                _infoTile(
                  user.gender.toLowerCase() == 'male'
                      ? Icons.male_rounded
                      : Icons.female_rounded,
                  'Giới tính',
                  user.genderVi,
                ),
                _infoTile(
                    Icons.bloodtype_outlined, 'Nhóm máu', user.bloodGroup),

                const Divider(height: 24),

                // ===== THỂ CHẤT =====
                _sectionTitle(
                    context, Icons.accessibility_new_rounded, 'Thể chất'),
                _infoTile(
                  Icons.height_rounded,
                  'Chiều cao',
                  user.height > 0
                      ? '${user.height.toStringAsFixed(1)} cm'
                      : '',
                ),
                _infoTile(
                  Icons.monitor_weight_outlined,
                  'Cân nặng',
                  user.weight > 0
                      ? '${user.weight.toStringAsFixed(1)} kg'
                      : '',
                ),
                _infoTile(
                    Icons.remove_red_eye_outlined, 'Màu mắt', user.eyeColor),
                _infoTile(Icons.face_rounded, 'Màu tóc', user.hairColor),

                const Divider(height: 24),

                // ===== CÔNG VIỆC & HỌC VẤN =====
                _sectionTitle(context, Icons.work_outline_rounded,
                    'Công việc & Học vấn'),
                _infoTile(Icons.school_outlined, 'Trường', user.university),
                _infoTile(
                    Icons.business_outlined, 'Công ty', user.companyName),
                _infoTile(Icons.badge_outlined, 'Chức vụ', user.companyTitle),
                _infoTile(
                    Icons.admin_panel_settings_outlined, 'Vai trò', user.role),

                const Divider(height: 24),

                // ===== ĐỊA CHỈ =====
                _sectionTitle(
                    context, Icons.location_on_outlined, 'Địa chỉ'),
                _infoTile(Icons.location_city_outlined, 'Thành phố',
                    user.addressCity),
                _infoTile(Icons.map_outlined, 'Bang/Tỉnh', user.addressState),
                _infoTile(Icons.flag_outlined, 'Quốc gia', user.addressCountry),
                _infoTile(Icons.home_outlined, 'Đầy đủ', user.addressFull),

                const Divider(height: 24),

                // ===== KHÁC =====
                _sectionTitle(context, Icons.device_hub_rounded, 'Khác'),
                _infoTile(Icons.wifi_outlined, 'IP', user.ip),

                const Divider(height: 24),

                // ===== THÔNG TIN APP =====
                _sectionTitle(
                    context, Icons.info_outline_rounded, 'Thông tin ứng dụng'),
                _infoTile(Icons.cloud_rounded, 'Tên app', 'Weather App'),
                _infoTile(Icons.update_rounded, 'Phiên bản', '1.0.0'),
                _infoTile(Icons.code_rounded, 'Framework', 'Flutter (Dart)'),
                _infoTile(Icons.api_rounded, 'Weather API', 'Open-Meteo'),
                _infoTile(Icons.login_rounded, 'Auth API', 'DummyJSON'),
                _infoTile(Icons.http_rounded, 'HTTP Client', 'Dio'),
                _infoTile(Icons.animation_rounded, 'Animation', 'Lottie'),
                _infoTile(Icons.save_rounded, 'Lưu trữ', 'SharedPreferences'),
                _infoTile(
                  Icons.description_outlined,
                  'Mô tả',
                  'Ứng dụng xem thời tiết hiện tại và dự báo 7 ngày, '
                      'hỗ trợ tìm kiếm thành phố toàn cầu',
                ),
                Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  child: InkWell(
    onTap: _openGithub,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.code, size: 17, color: Colors.grey.shade600),
        const SizedBox(width: 10),
        SizedBox(
          width: 76,
          child: Text(
            'GitHub',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'https://github.com/22t1020157/Weather-App',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    ),
  ),
),

                const SizedBox(height: 8),
                const Divider(),

                // ===== ĐĂNG XUẤT =====
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Đăng xuất',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _showLogoutDialog(context),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
      BuildContext context, IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // ===== FIX: ĐĂNG XUẤT =====
  void _showLogoutDialog(BuildContext context) {
    // Lưu navigator từ context của Drawer (KHÔNG phải của AlertDialog)
    final navigator = Navigator.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8),
            Text('Đăng xuất'),
          ],
        ),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              // Đóng dialog trước
              Navigator.pop(dialogContext);

              // Xoá token
              await StorageService().clearToken();

              // Navigate về Login
              navigator.pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}