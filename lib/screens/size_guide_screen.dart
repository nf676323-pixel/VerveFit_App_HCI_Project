import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/silhouette_painter.dart';
import 'quick_scan_screen.dart';

/// Screen 6 — Interactive Virtual Size Guide with CustomPainter Silhouette
class SizeGuideScreen extends StatefulWidget {
  final AppState appState;
  final Product? linkedProduct;

  const SizeGuideScreen({super.key, required this.appState, this.linkedProduct});

  @override
  State<SizeGuideScreen> createState() => _SizeGuideScreenState();
}

class _SizeGuideScreenState extends State<SizeGuideScreen> {
  late BodyProfile _working;
  late String _chartType;
  String _activeZone = '';

  @override
  void initState() {
    super.initState();
    _working = widget.appState.activeProfile.copyWith();
    _chartType = widget.linkedProduct?.chartType ?? 'tops';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final unit = s.unit;
    final rec = SizingEngine.recommend(_working, _chartType, product: widget.linkedProduct);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Virtual Size Guide'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'cm', label: Text('cm')),
                ButtonSegment(value: 'in', label: Text('in')),
              ],
              selected: {unit},
              onSelectionChanged: (v) => setState(() {
                s.setUnit(v.first);
                _working.unit = v.first;
              }),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Live Recommendation Card
          Card(
            color: VerveTheme.primarySoft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StatusPill(text: 'LIVE RECOMMENDATION', bg: Colors.white),
                        const SizedBox(height: 6),
                        Text('Size ${rec.size}', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: VerveTheme.primary, height: 1.05)),
                        const SizedBox(height: 4),
                        Text(rec.reason, style: const TextStyle(fontSize: 12, color: VerveTheme.inkSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConfidenceRing(percent: rec.confidence, size: 68),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Live Body Silhouette (CustomPainter)
          SilhouettePreview(profile: _working, unit: unit, activeZone: _activeZone),
          const SizedBox(height: 14),

          // Garment Category Switcher
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ('tops', 'Tops & Knits'),
                ('outerwear', 'Outerwear'),
                ('bottoms', 'Trousers'),
                ('dresses', 'Dresses'),
              ].map((t) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(t.$2),
                  selected: _chartType == t.$1,
                  selectedColor: VerveTheme.primary,
                  labelStyle: TextStyle(color: _chartType == t.$1 ? Colors.white : VerveTheme.ink, fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() => _chartType = t.$1),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Sliders Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Adjust Measurements', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  _sliderRow('Height', _working.height, 145, 205, SizingEngine.formatLength(_working.height, unit), '', (v) => setState(() => _working.height = v)),
                  _sliderRow('Weight', _working.weight, 42, 125, SizingEngine.formatWeight(_working.weight, unit), '', (v) => setState(() => _working.weight = v)),
                  _sliderRow('Chest / Bust', _working.chest, 78, 128, SizingEngine.formatLength(_working.chest, unit), 'chest', (v) => setState(() => _working.chest = v)),
                  _sliderRow('Waist', _working.waist, 60, 114, SizingEngine.formatLength(_working.waist, unit), 'waist', (v) => setState(() => _working.waist = v)),
                  _sliderRow('Hips', _working.hip, 84, 132, SizingEngine.formatLength(_working.hip, unit), 'hip', (v) => setState(() => _working.hip = v)),
                  _sliderRow('Shoulders', _working.shoulder, 36, 55, SizingEngine.formatLength(_working.shoulder, unit), 'shoulder', (v) => setState(() => _working.shoulder = v)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Body Shape & Fit Feel
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Body Shape', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['straight', 'athletic', 'hourglass', 'pear', 'broad'].map((sh) => ChoiceChip(
                      label: Text(sh[0].toUpperCase() + sh.substring(1)),
                      selected: _working.bodyShape == sh,
                      onSelected: (_) => setState(() => _working.bodyShape = sh),
                    )).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text('Preferred Fit Feel', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'snug', label: Text('Snug')),
                        ButtonSegment(value: 'regular', label: Text('Regular')),
                        ButtonSegment(value: 'relaxed', label: Text('Relaxed')),
                      ],
                      selected: {_working.fitPref},
                      onSelectionChanged: (v) => setState(() => _working.fitPref = v.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          EaseMeterCard(zones: rec.zones, title: 'Ease Tolerance Breakdown'),
          const SizedBox(height: 12),

          // Highlighted Size Chart Table
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Size Chart — ${rec.chartLabel}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 16,
                      headingRowHeight: 36,
                      dataRowMinHeight: 36,
                      dataRowMaxHeight: 40,
                      columns: const [
                        DataColumn(label: Text('Size')),
                        DataColumn(label: Text('Chest')),
                        DataColumn(label: Text('Waist')),
                        DataColumn(label: Text('Hips')),
                        DataColumn(label: Text('Shoulder')),
                      ],
                      rows: rec.chartRows.map((row) {
                        final matched = row.size == rec.size;
                        String rng(List<double> r) => unit == 'in'
                            ? '${SizingEngine.cmToIn(r[0]).toStringAsFixed(0)}–${SizingEngine.cmToIn(r[1]).toStringAsFixed(0)}"'
                            : '${r[0].round()}–${r[1].round()}';
                        return DataRow(
                          color: WidgetStateProperty.all(matched ? VerveTheme.primarySoft : null),
                          cells: [
                            DataCell(Text(matched ? '${row.size} ★' : row.size, style: TextStyle(fontWeight: matched ? FontWeight.w800 : FontWeight.w500, color: matched ? VerveTheme.primary : null))),
                            DataCell(Text(rng(row.chest))),
                            DataCell(Text(rng(row.waist))),
                            DataCell(Text(rng(row.hip))),
                            DataCell(Text(rng(row.shoulder))),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          ElevatedButton.icon(
            icon: const Icon(Icons.bookmark_added_outlined),
            label: const Text('Save to Active Body Profile'),
            onPressed: () {
              s.saveProfile(_working.copyWith(updatedAt: DateTime.now().toIso8601String().substring(0, 10)));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Saved "${_working.name}" — Size ${rec.size} applied across store')),
              );
            },
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.center_focus_weak_rounded),
            label: const Text('Open Quick Calibration Scan'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => QuickScanScreen(appState: s)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(String label, double val, double min, double max, String disp, String zone, ValueChanged<double> onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            Text(disp, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: VerveTheme.primary)),
          ],
        ),
        Slider(
          value: val.clamp(min, max),
          min: min,
          max: max,
          onChangeStart: (_) => setState(() => _activeZone = zone),
          onChangeEnd: (_) => setState(() => _activeZone = ''),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
