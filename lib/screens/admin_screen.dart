import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../config.dart';
import '../l10n.dart';
import '../order_service.dart';
import '../widgets/common.dart';

/// يفتح لوحة صاحب المطعم إن كان مسجّلًا، وإلا صفحة الدخول
class AdminGate extends StatelessWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context) =>
      OrderService.isAdmin ? const AdminScreen() : const AdminLoginScreen();
}

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final failMsg = tr(context, 'login_failed');
    final notAdminMsg = tr(context, 'not_admin');
    final nav = Navigator.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await OrderService.adminLogin(_email.text.trim(), _password.text);
      if (!OrderService.isAdmin) {
        await OrderService.logout();
        setState(() {
          _error = notAdminMsg;
          _loading = false;
        });
        return;
      }
      nav.pushReplacement(MaterialPageRoute(builder: (_) => const AdminScreen()));
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = failMsg;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'admin_login')),
        actions: themeAndPhoneActions(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: Logo(height: 110)),
          const SizedBox(height: 32),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
                labelText: tr(context, 'email'),
                prefixIcon: const Icon(Icons.alternate_email)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            textDirection: TextDirection.ltr,
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
                labelText: tr(context, 'password'),
                prefixIcon: const Icon(Icons.lock_outline)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Color(0xFFD64545))),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kOrange),
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(tr(context, 'login'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final Stream<List<Order>> _stream = OrderService.allOrders();

  @override
  void initState() {
    super.initState();
    OrderService.registerPush();
  }

  Future<void> _logout() async {
    final nav = Navigator.of(context);
    await OrderService.logout();
    if (kOwnerMode) {
      nav.pushReplacement(MaterialPageRoute(builder: (_) => const AdminLoginScreen()));
    } else {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: StreamBuilder<List<Order>>(
        stream: _stream,
        builder: (context, snap) {
          final all = snap.data ?? const <Order>[];
          final pending = all.where((o) => o.status == OrderStatus.pending).toList();
          final active = all
              .where((o) =>
                  o.status == OrderStatus.preparing || o.status == OrderStatus.onTheWay)
              .toList();
          final done = all.where((o) => !o.isActive).toList();

          return Scaffold(
            appBar: AppBar(
              title: Text(tr(context, 'admin')),
              actions: [
                ...themeAndPhoneActions(context),
                IconButton(
                  tooltip: tr(context, 'logout'),
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                ),
              ],
              bottom: TabBar(
                indicatorColor: kOrange,
                labelColor: kOrange,
                tabs: [
                  Tab(text: '${tr(context, 'tab_new')} (${pending.length})'),
                  Tab(text: '${tr(context, 'tab_active')} (${active.length})'),
                  Tab(text: tr(context, 'tab_done')),
                ],
              ),
            ),
            body: snap.hasError
                ? Center(child: Text(tr(context, 'error')))
                : !snap.hasData
                    ? const Center(child: CircularProgressIndicator())
                    : TabBarView(
                        children: [
                          _OrderList(orders: pending),
                          _OrderList(orders: active),
                          _OrderList(orders: done),
                        ],
                      ),
          );
        },
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  const _OrderList({required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(child: Text(tr(context, 'no_orders')));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _AdminOrderCard(order: orders[i]),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final Order order;
  const _AdminOrderCard({required this.order});

  Future<void> _set(BuildContext context, String status) async {
    final errMsg = tr(context, 'error');
    final messenger = ScaffoldMessenger.of(context);
    try {
      await OrderService.setStatus(order.id, status);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(errMsg)));
    }
  }

  Future<void> _reject(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr(ctx, 'reject_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr(ctx, 'cancel'))),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD64545)),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr(ctx, 'reject'))),
        ],
      ),
    );
    if (ok == true && context.mounted) await _set(context, OrderStatus.rejected);
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    final lang = langOf(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('#${o.code}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(width: 8),
                Text(DateFormat('HH:mm').format(o.createdAt),
                    style: const TextStyle(color: Colors.grey)),
                const Spacer(),
                StatusChip(status: o.status),
              ],
            ),
            const Divider(height: 20),
            _info(Icons.person_outline, o.customerName),
            InkWell(
              onTap: () => callNumber(o.phone),
              child: _info(Icons.phone_outlined, o.phone, color: kOrange),
            ),
            _info(Icons.location_on_outlined, o.address),
            if (o.note.isNotEmpty) _info(Icons.edit_note, o.note),
            const Divider(height: 20),
            for (final l in o.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(child: Text('${l.qty} × ${l.name(lang)}')),
                    Text(money(context, l.price * l.qty)),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(child: Text(tr(context, 'delivery'))),
                Text(money(context, o.deliveryFee)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                    child: Text(tr(context, 'total'),
                        style: const TextStyle(fontWeight: FontWeight.w800))),
                Text(money(context, o.total),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: kOrange, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 14),
            if (o.status == OrderStatus.pending)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2E9E5B),
                          minimumSize: const Size.fromHeight(48)),
                      onPressed: () => _set(context, OrderStatus.preparing),
                      icon: const Icon(Icons.check),
                      label: Text(tr(context, 'accept')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFD64545),
                          side: const BorderSide(color: Color(0xFFD64545)),
                          minimumSize: const Size.fromHeight(48)),
                      onPressed: () => _reject(context),
                      icon: const Icon(Icons.close),
                      label: Text(tr(context, 'reject')),
                    ),
                  ),
                ],
              ),
            if (o.status == OrderStatus.preparing)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7DF6),
                    minimumSize: const Size.fromHeight(48)),
                onPressed: () => _set(context, OrderStatus.onTheWay),
                icon: const Icon(Icons.delivery_dining),
                label: Text(tr(context, 'mark_on_the_way')),
              ),
            if (o.status == OrderStatus.onTheWay)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2E9E5B),
                    minimumSize: const Size.fromHeight(48)),
                onPressed: () => _set(context, OrderStatus.delivered),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(tr(context, 'mark_delivered')),
              ),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String text, {Color? color}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color ?? Colors.grey),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text,
                    style: TextStyle(
                        color: color, fontWeight: color != null ? FontWeight.w700 : null))),
          ],
        ),
      );
}


/// أزرار الوضع الداكن واللغة ورقم صاحب العمل (تظهر في شريط التطبيق)
List<Widget> themeAndPhoneActions(BuildContext context) {
  final state = context.watch<AppState>();
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    IconButton(
      tooltip: tr(context, 'dark_mode'),
      onPressed: state.toggleTheme,
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    ),
    IconButton(
      tooltip: kOwnerPhone,
      onPressed: () => callNumber(kOwnerPhone),
      icon: const Icon(Icons.phone_outlined),
    ),
  ];
}
