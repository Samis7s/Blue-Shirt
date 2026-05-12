import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/app_navigation_drawer.dart';
import '../widgets/app_page_route.dart';

import '../services/auth_routing_service.dart';
import '../services/biometric_login_service.dart';
import 'account_type_selection_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _service = AuthRoutingService();
  final _biometricService = BiometricLoginService();

  bool _isLoading = false;
  bool _isBiometricLoading = false;
  bool _canUseBiometricLogin = false;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricState();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FC),
        drawer: const AppNavigationDrawer(),
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('تسجيل الدخول'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Stack(
          children: [
            const _AuthBackdrop(),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Form(
                    key: _formKey,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.easeOutQuart,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF064C86,
                              ).withValues(alpha: 0.16),
                              blurRadius: 34,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _LoginHeader(),
                            const SizedBox(height: 22),
                            _AuthTextField(
                              controller: _email,
                              label: 'البريد الإلكتروني',
                              icon: Icons.alternate_email_rounded,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'أدخل البريد الإلكتروني';
                                }
                                if (!value.contains('@')) {
                                  return 'أدخل بريد إلكتروني صحيح';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _AuthTextField(
                              controller: _password,
                              label: 'كلمة المرور',
                              icon: Icons.lock_rounded,
                              obscureText: !_passwordVisible,
                              suffixIcon: IconButton(
                                tooltip: _passwordVisible
                                    ? 'إخفاء كلمة المرور'
                                    : 'إظهار كلمة المرور',
                                onPressed: () {
                                  setState(
                                    () => _passwordVisible = !_passwordVisible,
                                  );
                                },
                                icon: Icon(
                                  _passwordVisible
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'أدخل كلمة المرور';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 54,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF147DFF),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: _isLoading ? null : _login,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.login_rounded),
                                label: Text(
                                  _isLoading ? 'جاري الدخول...' : 'دخول',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            if (_canUseBiometricLogin) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 52,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF064C86),
                                    side: const BorderSide(
                                      color: Color(0x33147DFF),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  onPressed: _isLoading || _isBiometricLoading
                                      ? null
                                      : _loginWithBiometrics,
                                  icon: _isBiometricLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.fingerprint_rounded),
                                  label: Text(
                                    _isBiometricLoading
                                        ? 'جاري التحقق...'
                                        : 'الدخول بالبصمة',
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            _CreateAccountStrip(
                              onTap: () => Navigator.push(
                                context,
                                bluePageRoute(const AccountTypeSelectionPage()),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadBiometricState() async {
    final canUseBiometrics = await _biometricService.canUseBiometrics();
    final hasSavedLogin = await _biometricService.hasSavedLogin();

    if (!mounted) return;
    setState(() {
      _canUseBiometricLogin = canUseBiometrics && hasSavedLogin;
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _service.signIn(email: _email.text, password: _password.text);
      await _biometricService.saveLogin(
        email: _email.text,
        password: _password.text,
      );

      if (!mounted) return;
      _openSessionPage();
    } on AuthException catch (error) {
      _showError(_authMessage(error));
    } on AuthRoutingException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر تسجيل الدخول');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithBiometrics() async {
    setState(() => _isBiometricLoading = true);

    try {
      final credentials = await _biometricService.authenticateAndReadLogin();
      if (credentials == null) {
        _showError('لم يتم تفعيل الدخول بالبصمة لهذا الجهاز');
        return;
      }

      await _service.signIn(
        email: credentials.email,
        password: credentials.password,
      );

      if (!mounted) return;
      _openSessionPage();
    } on AuthException catch (error) {
      await _biometricService.clearLogin();
      if (mounted) {
        setState(() => _canUseBiometricLogin = false);
      }
      _showError(_authMessage(error));
    } on AuthRoutingException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('تعذر الدخول بالبصمة');
    } finally {
      if (mounted) setState(() => _isBiometricLoading = false);
    }
  }

  void _openSessionPage() {
    Navigator.pushAndRemoveUntil(
      context,
      bluePageRoute(const HomePage(initialIndex: 0)),
      (_) => false,
    );
  }

  String _authMessage(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'بيانات الدخول غير صحيحة';
    }
    if (message.contains('email not confirmed')) {
      return 'يجب تأكيد البريد الإلكتروني قبل الدخول';
    }
    if (message.contains('invalid email')) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return 'تعذر تسجيل الدخول: ${error.message}';
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _AuthBackdrop extends StatelessWidget {
  const _AuthBackdrop();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 230,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF073B75), Color(0xFF075EC6)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(36),
              bottomRight: Radius.circular(36),
            ),
          ),
        ),
        const Expanded(child: SizedBox()),
      ],
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            color: const Color(0xFF064C86),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF147DFF).withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(
            Icons.sports_soccer_rounded,
            color: Colors.white,
            size: 42,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'أهلاً بعودتك',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: const Color(0xFF082846),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'ادخل لحسابك وتابع كل شيء في بلو شيرت',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF607287),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF6F9FD),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE5EDF6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF168DFF), width: 1.5),
        ),
      ),
      validator: validator,
    );
  }
}

class _CreateAccountStrip extends StatelessWidget {
  final VoidCallback onTap;

  const _CreateAccountStrip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF064C86).withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFF168DFF).withValues(alpha: 0.16),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF064C86)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'ما عندك حساب؟ أنشئ طلب تسجيل جديد',
                style: TextStyle(
                  color: Color(0xFF082846),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Icon(Icons.arrow_back_rounded, color: Color(0xFF147DFF)),
          ],
        ),
      ),
    );
  }
}
