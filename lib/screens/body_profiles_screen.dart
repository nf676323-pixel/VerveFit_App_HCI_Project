import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'quick_scan_screen.dart';

/// Screen 8 — Saved Body Profiles Manager (Error Prevention Delete Dialog + Matrix)
class BodyProfilesScreen extends StatelessWidget {
  final AppState appState;
  const BodyProfilesScreen({super.key, required this.appState});

  void _confirmDelete(BuildContext context, BodyProfile p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Body Profile?'),
        content: Text('Are you sure you want to delete "${p.name}"? You can create a new profile anytime.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keep')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: VerveTheme.danger),
            onPressed: () {
              appState.deleteProfile(p.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted "${p.name}"')));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (ctx, _) {
        final active = appState.activeProfile;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Body Profiles'),
            actions: [
              IconButton(
                tooltip: 'Quick Scan',
                icon: const Icon(Icons.center_focus_weak_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => QuickScanScreen(appState: appState)),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...appState.profiles.map((p) {
                final isAct = p.id == active.id;
                final topRec = SizingEngine.recommend(p, 'tops');
                final botRec = SizingEngine.recommend(p, 'bottoms');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: isAct ? VerveTheme.primary : VerveTheme.border, width: isAct ? 2 : 1),
                    ),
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
                                  Row(
                                    children: [
                                      Text(p.name, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                                      const SizedBox(width: 8),
                                      if (isAct) const StatusPill(text: '● Active'),
                                    ],
                                  ),
                                  Text('${p.bodyShape} • ${p.fitPref} fit • Top ${topRec.size} / Bottom ${botRec.size}',
                                      style: const TextStyle(fontSize: 12, color: VerveTheme.inkMuted)),
                                ],
                              ),
                              ConfidenceRing(percent: topRec.confidence, size: 44, centerText: topRec.size),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _chip('Height', SizingEngine.formatLength(p.height, appState.unit)),
                              _chip('Chest', SizingEngine.formatLength(p.chest, appState.unit)),
                              _chip('Waist', SizingEngine.formatLength(p.waist, appState.unit)),
                              _chip('Hips', SizingEngine.formatLength(p.hip, appState.unit)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (!isAct)
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      appState.setActiveProfile(p.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Switched to "${p.name}"')),
                                      );
                                    },
                                    child: const Text('Set Active'),
                                  ),
                                ),
                              if (appState.profiles.length > 1) ...[
                                if (!isAct) const SizedBox(width: 8),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(foregroundColor: VerveTheme.danger),
                                  onPressed: () => _confirmDelete(context, p),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Size Matrix — ${active.name}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 10),
                      ...[
                        ('Tops & Knitwear', 'tops'),
                        ('Outerwear & Blazers', 'outerwear'),
                        ('Trousers & Active Bottoms', 'bottoms'),
                        ('Wrap & Slip Dresses', 'dresses'),
                      ].map((row) {
                        final r = SizingEngine.recommend(active, row.$2);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(row.$1, style: const TextStyle(fontSize: 13)),
                              StatusPill(text: 'Size ${r.size} (${r.confidence}%)'),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: VerveTheme.surfaceSubtle, borderRadius: BorderRadius.circular(10)),
      child: Text('$k: $v', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
    );
  }
}
