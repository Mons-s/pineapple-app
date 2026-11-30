import 'package:shared_preferences/shared_preferences.dart';

class BuyerProfile {
  static const _keyName = 'buyer_name';

  static Future<({String name})?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_keyName);
    if (name == null || name.isEmpty) return null;
    return (name: name);
  }

  static Future<void> save(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name.trim());
  }
}
