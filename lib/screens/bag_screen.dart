import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'checkout_screen.dart';

/// Screen 10 — Shopping Bag with Size-Mismatch Warning & 1-Tap Fix (HCI Heuristic #5)
class BagScreen extends StatefulWidget {
  final AppState appState;
  final bool showBack;
  final VoidCallback? onShopNow;

  const BagScreen({super.key, required this.appState, this.showBack = false, this.onShopNow});

  @override
  State<BagScreen> createState() => _BagScreenState();
}

class _BagScreenState extends State<BagScreen> {
  final _promoCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (ctx, _) {
        final s = widget.appState;
        final prof = s.activeProfile;
        final pct = ((s.subtotal - s.discount) / 120.0).clamp(0.0, 1.0);

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.showBack,
            title: Text('Shopping Bag (${s.cartCount})'),
          ),
          body: s.cart.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 54, color: VerveTheme.inkMuted),
                      const SizedBox(height: 10),
                      const Text('Your bag is empty', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      if (widget.onShopNow != null)
                        ElevatedButton(onPressed: widget.onShopNow, child: const Text('Explore 24 Garments')),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  children: [
                    // Free Shipping Progress Bar
                    Card(
                      color: VerveTheme.surfaceSubtle,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  s.remainingForFree == 0
                                      ? 'Free standard shipping unlocked!'
                                      : 'Add \$${s.remainingForFree.round()} more for free shipping',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                                Text('${(pct * 100).round()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(value: pct, minHeight: 7, borderRadius: BorderRadius.circular(99)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Cart Items with Live Fit Check
                    ...s.cart.map((c) {
                      final p = s.productById(c.productId);
                      final rec = SizingEngine.recommend(prof, p.chartType, product: p);
                      final ok = c.size == rec.size;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(p.image, width: 72, height: 96, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                                          Text('\$${(p.price * c.qty).round()}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                        ],
                                      ),
                                      Text('${c.color} • Size ${c.size}', style: const TextStyle(fontSize: 11.5, color: VerveTheme.inkMuted)),
                                      const SizedBox(height: 6),
                                      if (ok)
                                        StatusPill(text: '✓ Matches profile (${rec.confidence}%)')
                                      else
                                        Wrap(
                                          spacing: 6,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            StatusPill(text: '⚠ Rec: Size ${rec.size}', bg: VerveTheme.warningBg, fg: VerveTheme.warning),
                                            InkWell(
                                              onTap: () {
                                                s.updateCartSize(c.id, rec.size);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Updated to recommended Size ${rec.size}')),
                                                );
                                              },
                                              child: Text('Switch to ${rec.size}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: VerveTheme.primary, decoration: TextDecoration.underline)),
                                            ),
                                          ],
                                        ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(color: VerveTheme.surfaceSubtle, borderRadius: BorderRadius.circular(99)),
                                            child: Row(
                                              children: [
                                                IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.remove, size: 16), onPressed: () => s.updateCartQty(c.id, -1)),
                                                Text('${c.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                                IconButton(visualDensity: VisualDensity.compact, icon: const Icon(Icons.add, size: 16), onPressed: () => s.updateCartQty(c.id, 1)),
                                              ],
                                            ),
                                          ),
                                          TextButton(
                                            style: TextButton.styleFrom(foregroundColor: VerveTheme.danger),
                                            onPressed: () {
                                              final rem = s.removeCartItem(c.id);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: const Text('Item removed from bag'),
                                                  action: SnackBarAction(label: 'UNDO', onPressed: () => s.restoreCartItem(rem)),
                                                ),
                                              );
                                            },
                                            child: const Text('Remove'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    // Promo Code & Totals
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _promoCtrl,
                                    decoration: const InputDecoration(hintText: 'Promo code (try VERVE10)', isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () {
                                    final ok = s.applyPromo(_promoCtrl.text);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(ok ? 'Promo code applied!' : 'Try VERVE10 or FIT10 for 10% off')),
                                    );
                                  },
                                  child: const Text('Apply'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _line('Subtotal', '\$${s.subtotal.round()}'),
                            if (s.discount > 0) _line('Discount (${s.promoCode})', '−\$${s.discount.round()}', color: VerveTheme.success),
                            _line('Shipping', s.shipping == 0 ? 'Free' : '\$${s.shipping.round()}'),
                            const Divider(height: 18),
                            _line('Estimated Total', '\$${s.total.round()}', bold: true),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
          bottomNavigationBar: s.cart.isEmpty
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: VerveTheme.border))),
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => CheckoutScreen(appState: s)),
                      ),
                      child: Text('Proceed to Checkout — \$${s.total.round()}'),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _line(String k, String v, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: TextStyle(fontSize: bold ? 15 : 13, fontWeight: bold ? FontWeight.w800 : FontWeight.w500, color: color)),
          Text(v, style: TextStyle(fontSize: bold ? 17 : 13, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
