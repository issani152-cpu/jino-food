import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../image_links.dart';
import '../l10n.dart';
import '../menu_data.dart';
import '../order_service.dart';

String money(BuildContext context, int v) => '$v ${tr(context, 'da')}';

/// صورة الطبق، وإن لم توجد يظهر تصميم بديل بأيقونة الفئة
class DishImage extends StatelessWidget {
  final MenuItem item;
  const DishImage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // 1) رابط الصورة (image_links.dart)  2) صورة الطبق  3) صورة الفئة  4) أيقونة بديلة
    final url = kImageLinks[item.id] ?? '';
    final asset = Image.asset(
      item.imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => Image.asset(
        item.categoryImagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _placeholder(),
      ),
    );
    if (url.isEmpty) return asset;
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _placeholder(),
      errorBuilder: (context, error, stack) => asset,
    );
  }

  Widget _placeholder() {
    return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A2A2A), kBlack],
          ),
        ),
        child: Center(
          child: Icon(categoryIcon(item.category), size: 56, color: kOrange),
        ),
    );
  }
}

/// الشعار داخل إطار أبيض (حتى يبقى واضحًا في الوضع الداكن)
class Logo extends StatelessWidget {
  final double height;
  const Logo({super.key, this.height = 44});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Image.asset('assets/images/logo.jpg', height: height),
      ),
    );
  }
}

Future<void> callNumber(String phone) async {
  await launchUrl(Uri(scheme: 'tel', path: phone));
}

void showCallSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr(ctx, 'call_us'), style: Theme.of(ctx).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final p in kPhones)
            ListTile(
              leading: const Icon(Icons.phone, color: kOrange),
              title: Text(p, textDirection: TextDirection.ltr),
              onTap: () => callNumber(p),
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
}

Color statusColor(String status) {
  switch (status) {
    case OrderStatus.pending:
      return const Color(0xFFE0A100);
    case OrderStatus.preparing:
      return kOrange;
    case OrderStatus.onTheWay:
      return const Color(0xFF2E7DF6);
    case OrderStatus.delivered:
      return const Color(0xFF2E9E5B);
    case OrderStatus.rejected:
      return const Color(0xFFD64545);
  }
  return Colors.grey;
}

IconData statusIcon(String status) {
  switch (status) {
    case OrderStatus.pending:
      return Icons.hourglass_top_rounded;
    case OrderStatus.preparing:
      return Icons.soup_kitchen_outlined;
    case OrderStatus.onTheWay:
      return Icons.delivery_dining_outlined;
    case OrderStatus.delivered:
      return Icons.check_circle_outline;
    case OrderStatus.rejected:
      return Icons.cancel_outlined;
  }
  return Icons.receipt_long_outlined;
}

String statusText(BuildContext context, String status) =>
    tr(context, 'status_$status');

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 16, color: c),
          const SizedBox(width: 4),
          Text(statusText(context, status),
              style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}
