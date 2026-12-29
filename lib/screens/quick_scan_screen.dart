import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/silhouette_painter.dart';

/// Screen 7 — Privacy-First Quick Fit Calibration Scan (Simulated Guided Flow)
class QuickScanScreen extends StatefulWidget {
  final AppState appState;
  const QuickScanScreen({super.key, required this.appState});

  @override
  State<QuickScanScreen> createState() => _QuickScanScreenState();
}

class _QuickScanScreenState extends State<QuickScanScreen> {
  int _step = 0; // 0 intro, 1 scanning, 2 done
  double _progress = 0.0;

  Future<void> _startScan() async {
    setState(() {
      _step = 1;
      _progress = 0.15;
    });
    for (final p in [0.42, 0.74, 1.0]) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => _progress = p);
    }
    setState(() => _step = 2);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final prof = s.activeProfile;
    final rec = SizingEngine.recommend(prof, 'tops');

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Fit Calibration')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              color: VerveTheme.primarySoft,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, color: VerveTheme.primary, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Privacy-first demo: No photos are captured or uploaded. Landmark checks run locally.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: VerveTheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: SilhouettePreview(
                  profile: prof,
                  unit: s.unit,
                  activeZone: _step == 1 ? (_progress < 0.5 ? 'shoulder' : _progress < 0.8 ? 'chest' : 'waist') : '',
                ),
              ),
            ),
            if (_step == 1) ...[
              LinearProgressIndicator(value: _progress, minHeight: 8, borderRadius: BorderRadius.circular(99)),
              const SizedBox(height: 10),
              Text('Verifying proportions... ${(_progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
            ] else if (_step == 2) ...[
              Card(
                color: VerveTheme.successBg,
                child: ListTile(
                  leading: const Icon(Icons.check_circle_rounded, color: VerveTheme.success, size: 32),
                  title: Text('Calibration Complete — Size ${rec.size}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('${rec.confidence}% confidence across chest, waist, hips & shoulders.'),
                ),
              ),
              const SizedBox(height: 14),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(_step == 2 ? Icons.check_rounded : Icons.center_focus_strong_rounded),
                label: Text(_step == 0 ? 'Start 3-Second Calibration' : _step == 1 ? 'Calibrating...' : 'Done & Return'),
                onPressed: _step == 1
                    ? null
                    : () {
                        if (_step == 2) {
                          Navigator.pop(context);
                        } else {
                          _startScan();
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
