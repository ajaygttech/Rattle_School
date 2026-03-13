import 'package:flutter/material.dart';
import 'package:rook_academy_ui/src/auth/controllers/auth_controller.dart';
import 'package:rook_academy_ui/src/theme/app_theme.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _usePhone = true;
  bool _rememberMe = false;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight - 52),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isRegisterMode
                                ? 'Create new account'
                                : 'Sign in your account',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 33,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF232323),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _isRegisterMode
                                ? 'Please enter your mobile address and enter password'
                                : 'Please enter your mobile number and enter password',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: const Color(0xFF929292),
                              height: 1.28,
                            ),
                          ),
                          const SizedBox(height: 26),
                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_isRegisterMode) ...[
                                  _fieldLabel('Full name'),
                                  const SizedBox(height: 12),
                                  _styledField(
                                    isFocused: true,
                                    child: TextFormField(
                                      controller: _nameController,
                                      decoration: const InputDecoration(
                                        hintText: 'Enter your full name',
                                        suffixIcon:
                                            Icon(Icons.person_outline_rounded),
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().length < 3) {
                                          return 'Enter a valid full name.';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                                Row(
                                  children: [
                                    _tabButton('Email', !_usePhone),
                                    const SizedBox(width: 28),
                                    _tabButton('Phone', _usePhone),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _styledField(
                                  child: _usePhone
                                      ? TextFormField(
                                          controller: _phoneController,
                                          keyboardType: TextInputType.phone,
                                          decoration: const InputDecoration(
                                            hintText: 'Enter your phone',
                                            suffixIcon: Icon(
                                                Icons.phone_iphone_rounded),
                                          ),
                                          validator: (value) {
                                            if (_usePhone &&
                                                (value == null ||
                                                    value.trim().length < 10)) {
                                              return 'Enter a valid phone number.';
                                            }
                                            return null;
                                          },
                                        )
                                      : TextFormField(
                                          controller: _emailController,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          decoration: const InputDecoration(
                                            hintText: 'Enter your email',
                                            suffixIcon: Icon(
                                                Icons.mail_outline_rounded),
                                          ),
                                          validator: (value) {
                                            if (!_usePhone &&
                                                (value == null ||
                                                    !value.contains('@'))) {
                                              return 'Enter a valid email.';
                                            }
                                            return null;
                                          },
                                        ),
                                ),
                                const SizedBox(height: 20),
                                _fieldLabel('Password'),
                                const SizedBox(height: 12),
                                _styledField(
                                  isFocused: true,
                                  child: TextFormField(
                                    controller: _passwordController,
                                    obscureText: _hidePassword,
                                    decoration: InputDecoration(
                                      hintText: 'Enter your password',
                                      suffixIcon: IconButton(
                                        onPressed: () {
                                          setState(() =>
                                              _hidePassword = !_hidePassword);
                                        },
                                        icon: Icon(
                                          _hidePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.length < 6) {
                                        return 'Password must be at least 6 characters.';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                if (_isRegisterMode) ...[
                                  const SizedBox(height: 20),
                                  _fieldLabel('Confirm Password'),
                                  const SizedBox(height: 12),
                                  _styledField(
                                    child: TextFormField(
                                      controller: _confirmPasswordController,
                                      obscureText: _hideConfirmPassword,
                                      decoration: InputDecoration(
                                        hintText: 'Confirm password',
                                        suffixIcon: IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _hideConfirmPassword =
                                                  !_hideConfirmPassword;
                                            });
                                          },
                                          icon: Icon(
                                            _hideConfirmPassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value != _passwordController.text) {
                                          return 'Passwords do not match.';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!_isRegisterMode) ...[
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _rememberMe = !_rememberMe);
                                  },
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: _rememberMe
                                          ? AppTheme.accent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFFD1D1D1)),
                                    ),
                                    child: _rememberMe
                                        ? const Icon(Icons.check,
                                            size: 15, color: Colors.white)
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Remember me',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF8C8C8C),
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () =>
                                      _showSoon(context, 'Forgot password'),
                                  child: const Text('Forget password?'),
                                ),
                              ],
                            ),
                          ],
                          if (widget.controller.errorMessage != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE6E2),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                widget.controller.errorMessage!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFFAC3926),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          const SizedBox(height: 34),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF2D8092),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 18),
                              ),
                              onPressed:
                                  widget.controller.isBusy ? null : _submit,
                              child: widget.controller.isBusy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    )
                                  : Text(
                                      _isRegisterMode ? 'Sign up' : 'Sign in',
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isRegisterMode
                                    ? 'Already have an account? '
                                    : 'Don’t have an account? ',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: const Color(0xFF8E8E8E),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(
                                      () => _isRegisterMode = !_isRegisterMode);
                                },
                                child: Text(
                                  _isRegisterMode ? 'Sign in' : 'Sign up',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: const Color(0xFF2D8092),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              const Expanded(
                                  child: Divider(color: Color(0xFFD9D9D9))),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: Text(
                                  _isRegisterMode
                                      ? 'Sign up with'
                                      : 'Sign in with',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF9D9D9D),
                                  ),
                                ),
                              ),
                              const Expanded(
                                  child: Divider(color: Color(0xFFD9D9D9))),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _socialButton(
                                context,
                                label: 'f',
                                color: const Color(0xFF1877F2),
                                name: 'Facebook',
                              ),
                              const SizedBox(width: 16),
                              _socialButton(
                                context,
                                label: 'G',
                                color: const Color(0xFFDB4437),
                                name: 'Google',
                              ),
                              const SizedBox(width: 16),
                              _socialButton(
                                context,
                                icon: Icons.apple_rounded,
                                color: Colors.black,
                                name: 'Apple',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _tabButton(String label, bool active) {
    return GestureDetector(
      onTap: () => setState(() => _usePhone = label == 'Phone'),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: active ? const Color(0xFF232323) : const Color(0xFFB0B0B0),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 17,
            color: const Color(0xFF232323),
          ),
    );
  }

  Widget _styledField({
    required Widget child,
    bool isFocused = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFocused ? const Color(0xFF3F93A5) : const Color(0xFFE8E8E8),
          width: isFocused ? 1.5 : 1,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: const InputDecorationTheme(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _socialButton(
    BuildContext context, {
    String? label,
    IconData? icon,
    required Color color,
    required String name,
  }) {
    return InkWell(
      onTap: () => _showSoon(context, '$name sign-in'),
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, color: color, size: 28)
              : Text(
                  label!,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 28,
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isRegisterMode) {
      await widget.controller.register(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
      );
      return;
    }

    await widget.controller.signIn(
      identifier: _usePhone ? _phoneController.text : _emailController.text,
      usePhone: _usePhone,
      password: _passwordController.text,
    );
  }

  void _showSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature backend will be added next.')),
    );
  }
}
