import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _nameKey = 'user_name';
  static const String _emailKey = 'user_email';
  static const String _passwordKey = 'user_password';
  static const String _isLoggedInKey = 'is_logged_in';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _preferences.setString(_nameKey, name.trim());
    await _preferences.setString(_emailKey, email.trim().toLowerCase());
    await _preferences.setString(_passwordKey, password);
    await _preferences.setBool(_isLoggedInKey, true);
  }

  Future<bool> login({required String email, required String password}) async {
    final String? savedEmail = await _preferences.getString(_emailKey);

    final String? savedPassword = await _preferences.getString(_passwordKey);

    final bool emailMatches = savedEmail == email.trim().toLowerCase();

    final bool passwordMatches = savedPassword == password;

    if (emailMatches && passwordMatches) {
      await _preferences.setBool(_isLoggedInKey, true);

      return true;
    }

    return false;
  }

  Future<bool> hasRegisteredUser() async {
    final String? savedEmail = await _preferences.getString(_emailKey);

    final String? savedPassword = await _preferences.getString(_passwordKey);

    return savedEmail != null &&
        savedEmail.isNotEmpty &&
        savedPassword != null &&
        savedPassword.isNotEmpty;
  }

  Future<String?> getUserName() async {
    return _preferences.getString(_nameKey);
  }

  Future<bool> isLoggedIn() async {
    return await _preferences.getBool(_isLoggedInKey) ?? false;
  }

  Future<void> logout() async {
    await _preferences.setBool(_isLoggedInKey, false);
  }
}
