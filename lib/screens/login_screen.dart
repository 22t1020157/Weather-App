import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/animated_background.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  final _storageService = StorageService();

  // Login controllers
  final _loginFormKey = GlobalKey<FormState>();
  final _loginUsernameCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();

  // Register controllers
  final _registerFormKey = GlobalKey<FormState>();
  final _regFirstNameCtrl = TextEditingController();
  final _regLastNameCtrl = TextEditingController();
  final _regUsernameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();
  final _regConfirmPassCtrl = TextEditingController();
  final _regPhoneCtrl = TextEditingController();
  final _regAgeCtrl = TextEditingController();
  String _regGender = 'male';

  bool _isLoading = false;
  bool _obscureLogin = true;
  bool _obscureReg = true;
  bool _obscureRegConfirm = true;
  bool _checkingToken = true;
  bool _isLoginMode = true; // true = Login, false = Register

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: Curves.easeInOut,
    );
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    try {
      final token = await _storageService.getToken();
      if (token == null || token.isEmpty) {
        _showForm();
        return;
      }
      final user = await _authService.getProfile(token);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
        );
      }
    } catch (_) {
      try {
        await _storageService.clearToken();
      } catch (_) {}
      _showForm();
    }
  }

  void _showForm() {
    if (mounted) {
      setState(() => _checkingToken = false);
      _animCtrl.forward();
    }
  }

  void _toggleMode() {
    _animCtrl.reset();
    setState(() => _isLoginMode = !_isLoginMode);
    _animCtrl.forward();
  }

  // ===== ĐĂNG NHẬP =====
  Future<void> _login() async {
    if (!_loginFormKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = await _authService.login(
        _loginUsernameCtrl.text.trim(),
        _loginPasswordCtrl.text.trim(),
      );
      await _storageService.saveToken(user.accessToken);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
        );
      }
    } catch (e) {
      _showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ===== ĐĂNG KÝ =====
  Future<void> _register() async {
    if (!_registerFormKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final result = await _authService.register(
        firstName: _regFirstNameCtrl.text.trim(),
        lastName: _regLastNameCtrl.text.trim(),
        username: _regUsernameCtrl.text.trim(),
        email: _regEmailCtrl.text.trim(),
        password: _regPasswordCtrl.text.trim(),
        age: int.tryParse(_regAgeCtrl.text.trim()) ?? 0,
        gender: _regGender,
        phone: _regPhoneCtrl.text.trim(),
      );

      if (mounted) {
        _showSuccess(
          'Tạo tài khoản thành công!\n'
          'ID: ${result['id']}\n'
          'Username: ${result['username']}\n\n'
          'Lưu ý: Đây là API giả lập (DummyJSON),\n'
          'tài khoản không được lưu thật.\n'
          'Vui lòng dùng tài khoản có sẵn để đăng nhập.',
        );

        // Chuyển về form login
        _animCtrl.reset();
        setState(() => _isLoginMode = true);
        _animCtrl.forward();

        // Tự điền username vào form login
        _loginUsernameCtrl.text = _regUsernameCtrl.text.trim();
        _loginPasswordCtrl.clear();

        // Clear form register
        _regFirstNameCtrl.clear();
        _regLastNameCtrl.clear();
        _regUsernameCtrl.clear();
        _regEmailCtrl.clear();
        _regPasswordCtrl.clear();
        _regConfirmPassCtrl.clear();
        _regPhoneCtrl.clear();
        _regAgeCtrl.clear();
      }
    } catch (e) {
      _showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lỗi: $msg'),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Thành công'),
          ],
        ),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _loginUsernameCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _regFirstNameCtrl.dispose();
    _regLastNameCtrl.dispose();
    _regUsernameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPasswordCtrl.dispose();
    _regConfirmPassCtrl.dispose();
    _regPhoneCtrl.dispose();
    _regAgeCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(weatherCode: 3),

          if (_checkingToken)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Đang kiểm tra phiên đăng nhập...',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),

          if (!_checkingToken)
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      children: [
                        // ===== LOGO =====
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.cloud_rounded,
                            size: 60,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Weather App',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isLoginMode ? 'Đăng nhập' : 'Tạo tài khoản mới',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ===== FORM =====
                        if (_isLoginMode) _buildLoginForm(),
                        if (!_isLoginMode) _buildRegisterForm(),

                        const SizedBox(height: 20),

                        // ===== CHUYỂN MODE =====
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isLoginMode
                                  ? 'Chưa có tài khoản?'
                                  : 'Đã có tài khoản?',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                            TextButton(
                              onPressed: _isLoading ? null : _toggleMode,
                              child: Text(
                                _isLoginMode ? 'Đăng ký' : 'Đăng nhập',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ===== FORM ĐĂNG NHẬP =====
  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        children: [
          _buildField(
            controller: _loginUsernameCtrl,
            label: 'Tên đăng nhập',
            icon: Icons.person_outline,
            validator: (v) =>
                v == null || v.trim().isEmpty
                    ? 'Vui lòng nhập tên đăng nhập'
                    : null,
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _loginPasswordCtrl,
            label: 'Mật khẩu',
            icon: Icons.lock_outline,
            obscure: _obscureLogin,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureLogin
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Colors.white70,
              ),
              onPressed: () =>
                  setState(() => _obscureLogin = !_obscureLogin),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty
                    ? 'Vui lòng nhập mật khẩu'
                    : null,
          ),
          const SizedBox(height: 24),
          _buildButton('ĐĂNG NHẬP', _login),
        ],
      ),
    );
  }

  // ===== FORM ĐĂNG KÝ =====
  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        children: [
          // Họ & Tên trên cùng 1 hàng
          Row(
            children: [
              Expanded(
                child: _buildField(
                  controller: _regFirstNameCtrl,
                  label: 'Tên',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nhập tên' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildField(
                  controller: _regLastNameCtrl,
                  label: 'Họ',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nhập họ' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _regUsernameCtrl,
            label: 'Tên đăng nhập',
            icon: Icons.alternate_email,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Vui lòng nhập tên đăng nhập';
              }
              if (v.trim().length < 3) return 'Tối thiểu 3 ký tự';
              return null;
            },
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _regEmailCtrl,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Vui lòng nhập email';
              if (!v.contains('@') || !v.contains('.')) {
                return 'Email không hợp lệ';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _regPhoneCtrl,
            label: 'Số điện thoại',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Vui lòng nhập SĐT' : null,
          ),
          const SizedBox(height: 14),

          // Tuổi & Giới tính trên cùng 1 hàng
          Row(
            children: [
              Expanded(
                child: _buildField(
                  controller: _regAgeCtrl,
                  label: 'Tuổi',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Nhập tuổi';
                    final age = int.tryParse(v.trim());
                    if (age == null || age < 1 || age > 150) {
                      return 'Tuổi không hợp lệ';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _regGender,
                      dropdownColor: const Color(0xFF1565C0),
                      icon: const Icon(Icons.arrow_drop_down,
                          color: Colors.white70),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14),
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: 'male',
                          child: Row(
                            children: [
                              Icon(Icons.male, color: Colors.white70, size: 20),
                              SizedBox(width: 8),
                              Text('Nam'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'female',
                          child: Row(
                            children: [
                              Icon(Icons.female, color: Colors.white70, size: 20),
                              SizedBox(width: 8),
                              Text('Nữ'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _regGender = v);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _regPasswordCtrl,
            label: 'Mật khẩu',
            icon: Icons.lock_outline,
            obscure: _obscureReg,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureReg
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Colors.white70,
              ),
              onPressed: () =>
                  setState(() => _obscureReg = !_obscureReg),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Vui lòng nhập mật khẩu';
              }
              if (v.trim().length < 6) return 'Tối thiểu 6 ký tự';
              return null;
            },
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _regConfirmPassCtrl,
            label: 'Xác nhận mật khẩu',
            icon: Icons.lock_outline,
            obscure: _obscureRegConfirm,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureRegConfirm
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Colors.white70,
              ),
              onPressed: () => setState(
                  () => _obscureRegConfirm = !_obscureRegConfirm),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Vui lòng xác nhận mật khẩu';
              }
              if (v.trim() != _regPasswordCtrl.text.trim()) {
                return 'Mật khẩu không khớp';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          _buildButton('TẠO TÀI KHOẢN', _register),
        ],
      ),
    );
  }

  // ===== BUTTON CHUNG =====
  Widget _buildButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1565C0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
      ),
    );
  }

  // ===== TEXT FIELD CHUNG =====
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withOpacity(0.8),
          fontSize: 14,
        ),
        prefixIcon:
            Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        errorStyle:
            const TextStyle(color: Colors.yellowAccent, fontSize: 11),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
      ),
      validator: validator,
    );
  }
}