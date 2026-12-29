import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

/// Screen 13 — Order History, Tracking Stepper & One-Tap Free Size Exchange
class OrdersScreen extends StatefulWidget {
  final AppState appState;
  const OrdersScreen({super.key, required this.appState});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _filter = 'all';

  void _openExchangeSheet(StoreOrder o, OrderItem item) {
    final sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
    final curIdx = sizes.indexOf(item.size);
    String nextSz = sizes[(curIdx + 1).clamp(0, sizes.length - 1)];
    String reason = 'Feels slightly snug';

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Free Size Exchange', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Swap "${item.name}" from Size ${item.size}. Free shipping both ways.', style: const TextStyle(fontSize: 12.5, color: VerveTheme.inkSecondary)),
              const SizedBox(height: 14),
              const Text('Choose New Size', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: sizes.map((sz) => ChoiceChip(
                  label: Text(sz),
                  selected: nextSz == sz,
                  onSelected: (_) => setModal(() => nextSz = sz),
                )).toList(),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: reason,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: const [
                  DropdownMenuItem(value: 'Feels slightly snug', child: Text('Feels slightly snug')),
                  DropdownMenuItem(value: 'Feels slightly loose', child: Text('Feels slightly loose')),
                  DropdownMenuItem(value: 'Layering preference', child: Text('Layering preference')),
                ],
                onChanged: (v) => setModal(() => reason = v!),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    widget.appState.requestExchange(o.id, item.productId, item.size, nextSz, reason);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Free exchange confirmed (${item.size} → $nextSz)')),
                    );
                  },
                  child: const Text('Confirm Free Exchange'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (ctx, _) {
        final list = widget.appState.orders.where((o) => _filter == 'all' || o.status == _filter).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Orders & Exchanges')),
          body: Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: ['all', 'Ordered', 'Shipped', 'Delivered'].map((f) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f == 'all' ? 'All Orders' : f),
                      selected: _filter == f,
                      selectedColor: VerveTheme.primary,
                      labelStyle: TextStyle(color: _filter == f ? Colors.white : VerveTheme.ink, fontWeight: FontWeight.w600),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  )).toList(),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final o = list[i];
                    final bg = o.status == 'Delivered'
                        ? VerveTheme.successBg
                        : o.status == 'Shipped'
                            ? VerveTheme.infoBg
                            : VerveTheme.warningBg;
                    final fg = o.status == 'Delivered'
                        ? VerveTheme.success
                        : o.status == 'Shipped'
                            ? VerveTheme.info
                            : VerveTheme.warning;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(o.id, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                                      Text('${o.date} • \$${o.total.round()}', style: const TextStyle(fontSize: 12, color: VerveTheme.inkMuted)),
                                    ],
                                  ),
                                  StatusPill(text: o.status, bg: bg, fg: fg),
                                ],
                              ),
                              const SizedBox(height: 10),
                              LinearProgressIndicator(value: o.step / 4.0, minHeight: 6, borderRadius: BorderRadius.circular(99)),
                              const SizedBox(height: 10),
                              ...o.items.map((it) => Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(it.image, width: 48, height: 64, fit: BoxFit.cover)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                                          Text('Size ${it.size} • ${it.fitScore}% Fit Match', style: const TextStyle(fontSize: 11.5, color: VerveTheme.inkMuted)),
                                          if (it.exchangeNote != null)
                                            Text(it.exchangeNote!, style: const TextStyle(fontSize: 11, color: VerveTheme.info, fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    TextButton(onPressed: () => _openExchangeSheet(o, it), child: const Text('Swap')),
                                  ],
                                ),
                              )),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
