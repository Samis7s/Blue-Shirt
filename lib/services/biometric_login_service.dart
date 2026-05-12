import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricLoginService {
  static const _emailKey = 'biometric_login_email';
  static const _passwordKey = 'biometric_login_password';

  final FlutterSecureStorage _storage;
  final LocalAuthentication _auth;

  BiometricLoginService({
    FlutterSecureStorage? storage,
    LocalAuthentication? auth,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _auth = auth ?? LocalAuthentication();

  Future<bool> canUseBiometrics() async {
    final isSupported = await _auth.isDeviceSupported();
    final canCheck = await _auth.canCheckBiometrics;
    return isSupported && canCheck;
  }

  Future<bool> hasSavedLogin() async {
    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    return email != null &&
        email.isNotEmpty &&
        password != null &&
        password.isNotEmpty;
  }

  Future<void> saveLogin({required String email, required String password}) {
    final normalizedEmail = email.trim();
    return Future.wait([
      _storage.write(key: _emailKey, value: normalizedEmail),
      _storage.write(key: _passwordKey, value: password),
    ]);
  }

  Future<BiometricLoginCredentials?> authenticateAndReadLogin() async {
    final didAuthenticate = await _auth.authenticate(
      localizedReason: 'استخدم البصمة أو Face ID للدخول إلى حسابك',
      biometricOnly: true,
      persistAcrossBackgrounding: true,
    );

    if (!didAuthenticate) return null;

    final email = await _storage.read(key: _emailKey);
    final password = await _storage.read(key: _passwordKey);
    if (email == null ||
        password == null ||
        email.isEmpty ||
        password.isEmpty) {
      return null;
    }

    return BiometricLoginCredentials(email: email, password: password);
  }

  Future<void> clearLogin() {
    return Future.wait([
      _storage.delete(key: _emailKey),
      _storage.delete(key: _passwordKey),
    ]);
  }
}

class BiometricLoginCredentials {
  final String email;
  final String password;

  const BiometricLoginCredentials({
    required this.email,
    required this.password,
  });
}
