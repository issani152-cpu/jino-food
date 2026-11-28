import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'menu_data.dart';

/// حالة التطبيق: اللغة، الوضع الفاتح/الداكن، والسلة
class AppState extends ChangeNotifier {
  Locale locale = const Locale('ar');
  ThemeMode themeMode = ThemeMode.light;
  final Map<String, int> cart = {};

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      locale = Locale(p.getString('lang') ?? 'ar');
      themeMode = (p.getBool('dark') ?? false) ? ThemeMode.dark : ThemeMode.light;
    } catch (_) {}
  }

  Future<void> toggleLanguage() async {
    locale = Locale(locale.languageCode == 'ar' ? 'fr' : 'ar');
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setString('lang', locale.languageCode);
    } catch (_) {}
  }

  Future<void> toggleTheme() async {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setBool('dark', themeMode == ThemeMode.dark);
    } catch (_) {}
  }

  int qty(String id) => cart[id] ?? 0;

  void add(String id) {
    cart[id] = qty(id) + 1;
    notifyListeners();
  }

  void remove(String id) {
    final q = qty(id);
    if (q <= 1) {
      cart.remove(id);
    } else {
      cart[id] = q - 1;
    }
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  int get count => cart.values.fold(0, (a, b) => a + b);

  int get subtotal {
    var s = 0;
    cart.forEach((id, q) {
      final m = menuItemById(id);
      if (m != null) s += m.price * q;
    });
    return s;
  }

  int get deliveryFee => cart.isEmpty ? 0 : kDeliveryFee;
  int get total => subtotal + deliveryFee;
}
