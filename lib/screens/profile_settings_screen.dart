import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'auth_screen.dart';
import 'body_profiles_screen.dart';
import 'orders_screen.dart';
import 'quick_scan_screen.dart';
import 'wishlist_screen.dart';

/// Screen 14 — User Profile & Inclusive HCI Accessibility Controls
class ProfileSettingsScreen extends StatelessWidget {
  final AppState appState;
  const ProfileSettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (ctx, _) {
        final s = appState;
        final rec = SizingEngine.recommend(s.activeProfile, 'tops');
        final initials = s.userName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase();

        return Scaffold(
          appBar: AppBar(title: const Text('Profile & Accessibility')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User Identity Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: VerveTheme.primary,
                        child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.userName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                            Text(s.userEmail, style: const TextStyle(fontSize: 12.5, color: VerveTheme.inkMuted)),
                            const SizedBox(height: 6),
                            StatusPill(text: 'Active Fit: Size ${rec.size} (${rec.confidence}%)'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Quick Stats Row
              Row(
                children: [
                  _statCard('${s.orders.length}', 'Orders', () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersScreen(appState: s)))),
                  const SizedBox(width: 10),
                  _statCard('${s.wishlist.length}', 'Saved', () => Navigator.push(context, MaterialPageRoute(builder: (_) => WishlistScreen(appState: s)))),
                  const SizedBox(width: 10),
                  _statCard(rec.size, 'My Size', () => Navigator.push(context, MaterialPageRoute(builder: (_) => BodyProfilesScreen(appState: s)))),
                ],
              ),
              const SizedBox(height: 14),

              // Shortcuts
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.accessibility_new_rounded, color: VerveTheme.primary),
                      title: const Text('Saved Body Profiles', style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BodyProfilesScreen(appState: s))),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.center_focus_weak_rounded, color: VerveTheme.primary),
                      title: const Text('Quick Calibration Scan', style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuickScanScreen(appState: s))),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.local_shipping_outlined, color: VerveTheme.primary),
                      title: const Text('Orders & Free Exchanges', style: TextStyle(fontWeight: FontWeight.w600)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersScreen(appState: s))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Inclusive HCI Accessibility Panel
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('INCLUSIVE HCI ACCESSIBILITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: VerveTheme.primary, letterSpacing: 0.7)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Measurement Units', style: TextStyle(fontWeight: FontWeight.w600)),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'cm', label: Text('cm')),
                              ButtonSegment(value: 'in', label: Text('in')),
                            ],
                            selected: {s.unit},
                            onSelectionChanged: (v) => s.setUnit(v.first),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('High Contrast Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Pure black borders & stronger foreground ink'),
                        value: s.highContrast,
                        onChanged: s.toggleHighContrast,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Larger Text (1.15×)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Improves legibility across every screen'),
                        value: s.largeText,
                        onChanged: s.toggleLargeText,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Reduced Motion', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Minimizes animations for motion sensitivity'),
                        value: s.reducedMotion,
                        onChanged: s.toggleReducedMotion,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              OutlinedButton.icon(
                icon: const Icon(Icons.restore_rounded),
                label: const Text('Reset Demo Data'),
                onPressed: () {
                  s.resetDemo();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo data restored to defaults')));
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: VerveTheme.danger),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign Out / Switch Account'),
                onPressed: () {
                  s.signOut();
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AuthScreen(appState: s)));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard(String val, String lbl, VoidCallback onTap) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: VerveTheme.primary)),
                Text(lbl, style: const TextStyle(fontSize: 11.5, color: VerveTheme.inkMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
