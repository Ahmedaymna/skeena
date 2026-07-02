import 'package:shared_preferences/shared_preferences.dart';

class ProService {
  static const _key = 'is_pro_unlocked';
  static const validCode = 'AHMEDPRO';
  static const whatsappNumber = '201121669958'; // بصيغة دولية بدون +

  static Future<bool> isPro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  /// يعيد true إذا كان الكود صحيحًا ويفعّل PRO محليًا
  static Future<bool> tryActivate(String code) async {
    if (code.trim().toUpperCase() == validCode) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
      return true;
    }
    return false;
  }
}
