import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  static const _signedInKey = 'auth_signed_in';
  static const _userNameKey = 'auth_user_name';

  static Future<void> save(String userName) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_signedInKey, true);
    await preferences.setString(_userNameKey, userName);
  }

  static Future<String?> restoreUserName() async {
    final preferences = await SharedPreferences.getInstance();
    if (!(preferences.getBool(_signedInKey) ?? false)) return null;
    return preferences.getString(_userNameKey);
  }
}
