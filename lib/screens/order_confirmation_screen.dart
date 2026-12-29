import 'package:flutter/material.dart';
import '../main.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'orders_screen.dart';

/// Screen 12 — Order Confirmation & Fit Guarantee Receipt
class OrderConfirmationScreen extends StatelessWidget {
  final AppState appState;
  final StoreOrder order;

  const OrderConfirmationScreen({super.key, required this.appState, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: VerveTheme.primarySoft,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: VerveTheme.primary,
                    child: Icon(Icons.check_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 12),
                  const StatusPill(text: 'ORDER CONFIRMED', bg: Colors.white),
                  const SizedBox(height: 8),
                  const Text('Thank you for shopping with VerveFit!', textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Order ${order.id} • Total \$${order.total.round()}', style: const TextStyle(fontSize: 13.5, color: VerveTheme.inkSecondary, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Items & Fit Match Scores', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 10),
                  ...order.items.map((it) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(it.image, width: 48, height: 64, fit: BoxFit.cover)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              Text('${it.color} • Size ${it.size} × ${it.qty}', style: const TextStyle(fontSize: 11.5, color: VerveTheme.inkMuted)),
                              const SizedBox(height: 4),
                              StatusPill(text: '${it.fitScore}% Fit Match'),
                            ],
                          ),
                        ),
                        Text('\$${(it.price * it.qty).round()}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Card(
            color: VerveTheme.champagneSoft,
            child: ListTile(
              leading: Icon(Icons.verified_user_outlined, color: VerveTheme.primary),
              title: Text('30-Day Free Fit Guarantee', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              subtitle: Text('Swap any item size for free directly inside your Orders screen.'),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => OrdersScreen(appState: appState)),
            ),
            child: const Text('Track Order & Exchanges'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => MainNavigationShell(appState: appState)),
              (_) => false,
            ),
            child: const Text('Continue Shopping'),
          ),
        ],
      ),
    );
  }
}
