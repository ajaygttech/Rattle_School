import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/auth/controllers/auth_controller.dart';
import 'package:rook_academy_ui/src/auth/services/auth_backend.dart';
import 'package:rook_academy_ui/src/config/backend_config.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
  });

  final AuthController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _registerNameController = TextEditingController();
  final _registerPhoneController = TextEditingController();

  bool _isRegisterMode = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _registerNameController.dispose();
    _registerPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4EFE7),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHero(theme),
                  const SizedBox(height: 22),
                  _buildTabBar(theme),
                  const SizedBox(height: 16),
                  _buildCard(theme),
                  if (kDebugMode) ...[
                    const SizedBox(height: 16),
                    _messageBox(
                      theme,
                      text:
                          'API: ${BackendConfig.baseUrl}\n${BackendConfig.connectionHelp}',
                      background: const Color(0xFFF2EFE7),
                      foreground: const Color(0xFF5E685F),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHero(ThemeData theme) {
    final title = _isRegisterMode
        ? 'Register with\nmobile OTP'
        : 'Login with\nmobile OTP';
    final subtitle = _isRegisterMode
        ? 'Name aur mobile number dalo. OTP verify next screen par hoga.'
        : 'Mobile number dalo. OTP verification next screen par hogi.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0D4037),
            Color(0xFF1E6F5C),
            Color(0xFFCDAA5D),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'ROOK ACADEMY',
              style: theme.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.04,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.84),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE7E1D6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _modeButton(
              theme,
              label: 'Login',
              active: !_isRegisterMode,
              onTap: () => setState(() => _isRegisterMode = false),
            ),
          ),
          Expanded(
            child: _modeButton(
              theme,
              label: 'Register',
              active: _isRegisterMode,
              onTap: () => setState(() => _isRegisterMode = true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton(
    ThemeData theme, {
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF0D4037) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            color: active ? Colors.white : const Color(0xFF52605B),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: _isRegisterMode ? _buildRegister(theme) : _buildLogin(theme),
    );
  }

  Widget _buildLogin(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E2824),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Mobile number enter karo. OTP verification next screen par hogi.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF67736E),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 22),
        Form(
          key: _loginFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel(context, 'Mobile number'),
              const SizedBox(height: 10),
              _inputShell(
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    color: Color(0xFF1E2824),
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: const Color(0xFF0D4037),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.phone_android_rounded),
                    hintText: 'Enter mobile number',
                    hintStyle: TextStyle(color: Color(0xFF7C8783)),
                  ),
                  validator: _validatePhone,
                ),
              ),
            ],
          ),
        ),
        if (widget.controller.errorMessage != null) ...[
          const SizedBox(height: 16),
          _messageBox(
            theme,
            text: widget.controller.errorMessage!,
            background: const Color(0xFFFFEFE8),
            foreground: const Color(0xFF9C3F1E),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0D4037),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: widget.controller.isBusy ? null : _openLoginOtp,
            child: widget.controller.isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Continue to OTP',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegister(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create account',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E2824),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Name aur mobile number dalo. OTP verification next screen par hogi.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF67736E),
            height: 1.45,
          ),
        ),
        const SizedBox(height: 22),
        Form(
          key: _registerFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel(context, 'Full name'),
              const SizedBox(height: 10),
              _inputShell(
                child: TextFormField(
                  controller: _registerNameController,
                  style: const TextStyle(
                    color: Color(0xFF1E2824),
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: const Color(0xFF0D4037),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_rounded),
                    hintText: 'Enter full name',
                    hintStyle: TextStyle(color: Color(0xFF7C8783)),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 3) {
                      return 'Enter a valid full name.';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 18),
              _fieldLabel(context, 'Mobile number'),
              const SizedBox(height: 10),
              _inputShell(
                child: TextFormField(
                  controller: _registerPhoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    color: Color(0xFF1E2824),
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: const Color(0xFF0D4037),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.phone_android_rounded),
                    hintText: 'Enter mobile number',
                    hintStyle: TextStyle(color: Color(0xFF7C8783)),
                  ),
                  validator: _validatePhone,
                ),
              ),
            ],
          ),
        ),
        if (widget.controller.errorMessage != null) ...[
          const SizedBox(height: 16),
          _messageBox(
            theme,
            text: widget.controller.errorMessage!,
            background: const Color(0xFFFFEFE8),
            foreground: const Color(0xFF9C3F1E),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0D4037),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: widget.controller.isBusy ? null : _openRegisterOtp,
            child: widget.controller.isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Continue to OTP',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: const Color(0xFF20312B),
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _inputShell({required Widget child}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6F1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3DED4)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: const InputDecorationTheme(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _messageBox(
    ThemeData theme, {
    required String text,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String? _validatePhone(String? value) {
    final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.length < 10) {
      return 'Enter a valid mobile number.';
    }
    return null;
  }

  Future<void> _openLoginOtp() async {
    if (!_loginFormKey.currentState!.validate()) {
      return;
    }

    final phone = _phoneController.text.trim();
    final result = await widget.controller.sendLoginOtp(phone: phone);
    if (!mounted || result == null) {
      final message = widget.controller.errorMessage ?? '';
      if (message.toLowerCase().contains('not registered')) {
        setState(() {
          _isRegisterMode = true;
          _registerPhoneController.text = phone;
        });
      }
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _LoginOtpScreen(
          controller: widget.controller,
          phone: phone,
          dispatchResult: result,
        ),
      ),
    );
  }

  Future<void> _openRegisterOtp() async {
    if (!_registerFormKey.currentState!.validate()) {
      return;
    }

    final name = _registerNameController.text.trim();
    final phone = _registerPhoneController.text.trim();
    final result = await widget.controller.sendRegistrationOtp(
      name: name,
      phone: phone,
    );
    if (!mounted || result == null) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _RegisterOtpScreen(
          controller: widget.controller,
          name: name,
          phone: phone,
          dispatchResult: result,
        ),
      ),
    );
  }
}

class _LoginOtpScreen extends StatefulWidget {
  const _LoginOtpScreen({
    required this.controller,
    required this.phone,
    required this.dispatchResult,
  });

  final AuthController controller;
  final String phone;
  final OtpDispatchResult dispatchResult;

  @override
  State<_LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends State<_LoginOtpScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFE7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF1E2824),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verify login OTP',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E2824),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the verification code sent to ${widget.phone}.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF67736E),
                      height: 1.45,
                    ),
                  ),
                  if (widget.dispatchResult.debugOtp != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7EE),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'Dev OTP: ${widget.dispatchResult.debugOtp}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF1F6A3A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ] else if (widget.dispatchResult.message.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F1E8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        widget.dispatchResult.message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF5B6159),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        style: const TextStyle(
                          color: Color(0xFF1E2824),
                          fontWeight: FontWeight.w700,
                        ),
                        cursorColor: const Color(0xFF0D4037),
                        decoration: const InputDecoration(
                          counterText: '',
                          prefixIcon: Icon(Icons.password_rounded),
                          hintText: 'Enter 4 digit OTP',
                          hintStyle: TextStyle(color: Color(0xFF7C8783)),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  if (widget.controller.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEFE8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        widget.controller.errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF9C3F1E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0D4037),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: widget.controller.isBusy ? null : _verify,
                      child: widget.controller.isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Verify OTP'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _verify() async {
    if (_otpController.text.trim().length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 4 digit OTP.')),
      );
      return;
    }

    final success = await widget.controller.verifyLoginOtp(
      phone: widget.phone,
      otp: _otpController.text.trim(),
    );
    if (!mounted || !success) return;
    Navigator.of(context).pop();
  }
}

class _RegisterOtpScreen extends StatefulWidget {
  const _RegisterOtpScreen({
    required this.controller,
    required this.name,
    required this.phone,
    required this.dispatchResult,
  });

  final AuthController controller;
  final String name;
  final String phone;
  final OtpDispatchResult dispatchResult;

  @override
  State<_RegisterOtpScreen> createState() => _RegisterOtpScreenState();
}

class _RegisterOtpScreenState extends State<_RegisterOtpScreen> {
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFE7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF1E2824),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verify registration OTP',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E2824),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the verification code sent to ${widget.phone}.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF67736E),
                      height: 1.45,
                    ),
                  ),
                  if (widget.dispatchResult.debugOtp != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7EE),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'Dev OTP: ${widget.dispatchResult.debugOtp}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF1F6A3A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ] else if (widget.dispatchResult.message.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F1E8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        widget.dispatchResult.message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF5B6159),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: TextFormField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        style: const TextStyle(
                          color: Color(0xFF1E2824),
                          fontWeight: FontWeight.w700,
                        ),
                        cursorColor: const Color(0xFF0D4037),
                        decoration: const InputDecoration(
                          counterText: '',
                          prefixIcon: Icon(Icons.password_rounded),
                          hintText: 'Enter 4 digit OTP',
                          hintStyle: TextStyle(color: Color(0xFF7C8783)),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  if (widget.controller.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEFE8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        widget.controller.errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF9C3F1E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0D4037),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: widget.controller.isBusy ? null : _verify,
                      child: widget.controller.isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Verify OTP'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _verify() async {
    if (_otpController.text.trim().length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 4 digit OTP.')),
      );
      return;
    }

    final success = await widget.controller.verifyRegistrationOtp(
      name: widget.name,
      phone: widget.phone,
      otp: _otpController.text.trim(),
    );
    if (!mounted || !success) return;
    Navigator.of(context).pop();
  }
}
