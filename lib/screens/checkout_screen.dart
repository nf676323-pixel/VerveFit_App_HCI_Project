import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'order_confirmation_screen.dart';

/// Screen 11 — Validated 3-Step Mobile Checkout
class CheckoutScreen extends StatefulWidget {
  final AppState appState;
  const CheckoutScreen({super.key, required this.appState});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController(text: 'Maya Lin');
  final _addrCtrl = TextEditingController(text: '42 Orchard Lane, Apt 4B');
  final _cityCtrl = TextEditingController(text: 'Austin');
  final _zipCtrl = TextEditingController(text: '78701');
  String _delivery = 'Standard Free Delivery';
  String _payment = 'Card ending in 4242';

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final ship = _delivery.contains('Express') ? 18.0 : s.shipping;
    final totalDue = s.subtotal - s.discount + ship;

    return Scaffold(
      appBar: AppBar(title: const Text('Secure Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            // Progress Indicator (HCI Heuristic #1)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  CircleAvatar(radius: 11, backgroundColor: VerveTheme.primary, child: Text('1', style: TextStyle(fontSize: 11, color: Colors.white))),
                  SizedBox(width: 5),
                  Text('Address', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: VerveTheme.primary)),
                  Expanded(child: Divider(indent: 8, endIndent: 8)),
                  CircleAvatar(radius: 11, backgroundColor: VerveTheme.primary, child: Text('2', style: TextStyle(fontSize: 11, color: Colors.white))),
                  SizedBox(width: 5),
                  Text('Delivery', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: VerveTheme.primary)),
                  Expanded(child: Divider(indent: 8, endIndent: 8)),
                  CircleAvatar(radius: 11, backgroundColor: VerveTheme.primary, child: Text('3', style: TextStyle(fontSize: 11, color: Colors.white))),
                  SizedBox(width: 5),
                  Text('Pay', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: VerveTheme.primary)),
                ],
              ),
            ),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('1. Shipping Address', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                      validator: (v) => (v == null || v.trim().length < 2) ? 'Enter recipient name' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _addrCtrl,
                      decoration: const InputDecoration(labelText: 'Street Address'),
                      validator: (v) => (v == null || v.trim().length < 5) ? 'Enter valid street address' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _cityCtrl,
                            decoration: const InputDecoration(labelText: 'City'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _zipCtrl,
                            decoration: const InputDecoration(labelText: 'ZIP'),
                            validator: (v) => (v == null || v.trim().length < 3) ? 'Required' : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('2. Delivery Speed', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Standard (4–6 days)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Carbon-neutral parcel shipping', style: TextStyle(fontSize: 11.5)),
                      secondary: Text(s.shipping == 0 ? 'Free' : '\$${s.shipping.round()}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      value: 'Standard Free Delivery',
                      groupValue: _delivery,
                      onChanged: (v) => setState(() => _delivery = v!),
                    ),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Express 2-Day', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      subtitle: const Text('Priority tracked courier', style: TextStyle(fontSize: 11.5)),
                      secondary: const Text('\$18', style: TextStyle(fontWeight: FontWeight.w800)),
                      value: 'Express 2-Day Delivery',
                      groupValue: _delivery,
                      onChanged: (v) => setState(() => _delivery = v!),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('3. Payment Method', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Card ending in 4242', 'Apple Pay', 'Cash on Delivery'].map((m) => ChoiceChip(
                        label: Text(m.replaceAll('ending in ', '••')),
                        selected: _payment == m,
                        onSelected: (_) => setState(() => _payment = m),
                      )).toList(),
                    ),
                    const SizedBox(height: 6),
                    const Text('Demo checkout — no real card charge occurs.', style: TextStyle(fontSize: 11.5, color: VerveTheme.inkMuted)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            Card(
              color: VerveTheme.primarySoft,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Due', style: TextStyle(fontSize: 12, color: VerveTheme.inkSecondary)),
                        Text('Includes 30-day Fit Guarantee', style: TextStyle(fontSize: 11, color: VerveTheme.primary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Text('\$${totalDue.round()}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: VerveTheme.primary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: VerveTheme.border))),
          child: ElevatedButton(
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              final order = s.placeOrder(
                address: '${_addrCtrl.text.trim()}, ${_cityCtrl.text.trim()} ${_zipCtrl.text.trim()}',
                deliveryMethod: _delivery,
                paymentMethod: _payment,
              );
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => OrderConfirmationScreen(appState: s, order: order)),
              );
            },
            child: Text('Place Order — \$${totalDue.round()}'),
          ),
        ),
      ),
    );
  }
}
