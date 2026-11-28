import 'package:flutter/material.dart';

class MenuItem {
  final String id;
  final String category;
  final String nameAr;
  final String nameFr;
  final int price;

  const MenuItem(this.id, this.category, this.nameAr, this.nameFr, this.price);

  String name(String lang) => lang == 'fr' ? nameFr : nameAr;

  /// ضع صورة الطبق بهذا الاسم في المجلد assets/images/menu/
  String get imagePath => 'assets/images/menu/$id.jpg';

  /// صورة عامة للفئة كلها (مثلًا cat_tacos.jpg) تُستعمل إن لم توجد صورة الطبق
  String get categoryImagePath => 'assets/images/menu/cat_$category.jpg';
}

class MenuCategory {
  final String id;
  final IconData icon;
  const MenuCategory(this.id, this.icon);
}

const List<MenuCategory> kCategories = [
  MenuCategory('pizza', Icons.local_pizza_outlined),
  MenuCategory('sandwich', Icons.lunch_dining_outlined),
  MenuCategory('tacos', Icons.kebab_dining_outlined),
  MenuCategory('malfouf', Icons.takeout_dining_outlined),
  MenuCategory('plat', Icons.restaurant_outlined),
];

/// قائمة الطعام والأسعار (بالدينار الجزائري)
const List<MenuItem> kMenu = [
  // بيتزا
  MenuItem('pizza_margherita', 'pizza', 'بيتزا مارغريتا', 'Pizza Margherita', 250),
  MenuItem('pizza_poulet', 'pizza', 'بيتزا دجاج', 'Pizza Poulet', 350),
  MenuItem('pizza_merguez', 'pizza', 'بيتزا مرقاز', 'Pizza Merguez', 350),
  MenuItem('pizza_kebda', 'pizza', 'بيتزا كبدة', 'Pizza Kebda', 450),
  MenuItem('pizza_viande_hachee', 'pizza', 'بيتزا لحم مفروم', 'Pizza Viande hachée', 350),
  MenuItem('pizza_thon', 'pizza', 'بيتزا تونة', 'Pizza Thon', 350),
  MenuItem('pizza_4_saisons', 'pizza', 'بيتزا 4 فصول', 'Pizza 4 Saisons', 600),
  MenuItem('pizza_boisee', 'pizza', 'بيتزا بوازي', 'Pizza Boisée', 350),
  MenuItem('pizza_3_fromages', 'pizza', 'بيتزا 3 أجبان', 'Pizza 3 Fromages', 400),
  // صندويتش
  MenuItem('sandwich_marini', 'sandwich', 'صندويتش ماريني', 'Sandwich Marini', 300),
  MenuItem('sandwich_kebda', 'sandwich', 'صندويتش كبدة', 'Sandwich Kebda', 350),
  MenuItem('sandwich_merguez', 'sandwich', 'صندويتش مرقاز', 'Sandwich Merguez', 300),
  MenuItem('sandwich_viande', 'sandwich', 'صندويتش لحم', 'Sandwich Viande', 350),
  MenuItem('sandwich_mix', 'sandwich', 'صندويتش ميكس', 'Sandwich Mix', 400),
  // تاكوس
  MenuItem('tacos_poulet', 'tacos', 'تاكوس دجاج', 'Tacos Poulet', 400),
  MenuItem('tacos_kebda', 'tacos', 'تاكوس كبدة', 'Tacos Kebda', 450),
  MenuItem('tacos_viande', 'tacos', 'تاكوس لحم', 'Tacos Viande', 450),
  MenuItem('tacos_mix', 'tacos', 'تاكوس ميكس', 'Tacos Mix', 500),
  // ملفوف
  MenuItem('malfouf_poulet', 'malfouf', 'ملفوف دجاج', 'Malfouf Poulet', 300),
  MenuItem('malfouf_kebda', 'malfouf', 'ملفوف كبدة', 'Malfouf Kebda', 350),
  MenuItem('malfouf_viande', 'malfouf', 'ملفوف لحم', 'Malfouf Viande', 350),
  MenuItem('malfouf_mix', 'malfouf', 'ملفوف ميكس', 'Malfouf Mix', 400),
  // أطباق
  MenuItem('plat_poulet', 'plat', 'طبق دجاج', 'Plat Poulet', 400),
  MenuItem('plat_merguez', 'plat', 'طبق مرقاز', 'Plat Merguez', 400),
  MenuItem('plat_kebda', 'plat', 'طبق كبدة', 'Plat Kebda', 500),
  MenuItem('plat_viande', 'plat', 'طبق لحم', 'Plat Viande', 500),
  MenuItem('plat_mix', 'plat', 'طبق ميكس', 'Plat Mix', 800),
];

MenuItem? menuItemById(String id) {
  for (final m in kMenu) {
    if (m.id == id) return m;
  }
  return null;
}

IconData categoryIcon(String id) {
  for (final c in kCategories) {
    if (c.id == id) return c.icon;
  }
  return Icons.restaurant_outlined;
}
