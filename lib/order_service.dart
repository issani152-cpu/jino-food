import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase, SupabaseClient;

import 'config.dart';

class OrderStatus {
  static const pending = 'pending';
  static const preparing = 'preparing';
  static const onTheWay = 'on_the_way';
  static const delivered = 'delivered';
  static const rejected = 'rejected';
}

class OrderLine {
  final String id;
  final String nameAr;
  final String nameFr;
  final int price;
  final int qty;

  OrderLine(this.id, this.nameAr, this.nameFr, this.price, this.qty);

  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
        (m['id'] ?? '').toString(),
        (m['name_ar'] ?? '').toString(),
        (m['name_fr'] ?? '').toString(),
        (m['price'] as num?)?.toInt() ?? 0,
        (m['qty'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() =>
      {'id': id, 'name_ar': nameAr, 'name_fr': nameFr, 'price': price, 'qty': qty};

  String name(String lang) => lang == 'fr' ? nameFr : nameAr;
}

class Order {
  final String id;
  final String code;
  final String customerName;
  final String phone;
  final String address;
  final String note;
  final List<OrderLine> items;
  final int subtotal;
  final int deliveryFee;
  final int total;
  final String status;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.code,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.note,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  bool get isActive =>
      status == OrderStatus.pending ||
      status == OrderStatus.preparing ||
      status == OrderStatus.onTheWay;

  factory Order.fromMap(Map<String, dynamic> m) {
    final rawItems = (m['items'] as List?) ?? const [];
    return Order(
      id: m['id'].toString(),
      code: (m['code'] ?? '').toString(),
      customerName: (m['customer_name'] ?? '').toString(),
      phone: (m['phone'] ?? '').toString(),
      address: (m['address'] ?? '').toString(),
      note: (m['note'] ?? '').toString(),
      items: rawItems
          .map((e) => OrderLine.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      subtotal: (m['subtotal'] as num?)?.toInt() ?? 0,
      deliveryFee: (m['delivery_fee'] as num?)?.toInt() ?? 0,
      total: (m['total'] as num?)?.toInt() ?? 0,
      status: (m['status'] ?? OrderStatus.pending).toString(),
      createdAt: DateTime.tryParse((m['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }
}

class OrderService {
  static SupabaseClient get _db => Supabase.instance.client;

  static String? get currentUserId => _db.auth.currentUser?.id;
  static String? get currentEmail => _db.auth.currentUser?.email;
  static bool get isAdmin =>
      (currentEmail ?? '').toLowerCase() == kAdminEmail.toLowerCase();

  static String? _deviceId;

  /// معرّف عشوائي لكل هاتف (بدون أي حساب أو تسجيل دخول)
  static Future<String> deviceId() async {
    if (_deviceId != null) return _deviceId!;
    String? id;
    SharedPreferences? p;
    try {
      p = await SharedPreferences.getInstance();
      id = p.getString('device_id');
    } catch (_) {}
    if (id == null || id.length < 30) {
      final r = Random.secure();
      final b = List<int>.generate(16, (_) => r.nextInt(256));
      b[6] = (b[6] & 0x0f) | 0x40;
      b[8] = (b[8] & 0x3f) | 0x80;
      final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
      id = '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
          '${h.substring(16, 20)}-${h.substring(20)}';
      try {
        await p?.setString('device_id', id);
      } catch (_) {}
    }
    _deviceId = id;
    return id;
  }

  static String _makeCode() {
    final r = Random();
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final a = letters[r.nextInt(letters.length)];
    final b = letters[r.nextInt(letters.length)];
    return 'JF-$a$b${r.nextInt(900) + 100}';
  }

  static Future<void> placeOrder({
    required String name,
    required String phone,
    required String address,
    required String note,
    required List<OrderLine> items,
    required int subtotal,
    required int deliveryFee,
  }) async {
    final uid = await deviceId();
    await _db.from(kOrdersTable).insert({
      'code': _makeCode(),
      'customer_id': uid,
      'customer_name': name,
      'phone': phone,
      'address': address,
      'note': note,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'total': subtotal + deliveryFee,
      'status': OrderStatus.pending,
    });
  }

  /// طلبات هذا الهاتف (تحديث كل 5 ثوانٍ)
  static Stream<List<Order>> myOrders() async* {
    final id = await deviceId();
    while (true) {
      try {
        final rows = await _db.rpc('jino_my_orders', params: {'p_device': id});
        yield (rows as List)
            .map((e) => Order.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {
        yield const <Order>[];
      }
      await Future<void>.delayed(const Duration(seconds: 5));
    }
  }

  /// كل الطلبات (لصاحب المطعم فقط)
  static Stream<List<Order>> allOrders() {
    return _db
        .from(kOrdersTable)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Order.fromMap).toList());
  }

  static Future<void> setStatus(String orderId, String status) async {
    await _db.from(kOrdersTable).update({'status': status}).eq('id', orderId);
  }

  static Future<void> adminLogin(String email, String password) async {
    await _db.auth.signInWithPassword(email: email, password: password);
  }

  /// تسجيل هاتف صاحب المطعم لاستقبال إشعارات الطلبات (حتى والتطبيق مغلق)
  static Future<void> registerPush() async {
    try {
      final m = FirebaseMessaging.instance;
      await m.requestPermission();
      final t = await m.getToken();
      if (t != null) await _db.from('jino_owner_devices').upsert({'token': t});
      m.onTokenRefresh.listen((n) {
        _db.from('jino_owner_devices').upsert({'token': n}).catchError((_) => null);
      });
    } catch (_) {}
  }

  static Future<void> logout() async {
    try {
      final t = await FirebaseMessaging.instance.getToken();
      if (t != null) await _db.from('jino_owner_devices').delete().eq('token', t);
    } catch (_) {}
    await _db.auth.signOut();
  }
}
