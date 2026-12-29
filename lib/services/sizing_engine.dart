import '../data/catalog_data.dart';
import '../models/models.dart';

/// Weighted Virtual Size Guide Engine
/// Computes personalized size recommendations (XS–XXL), confidence score %,
/// alternative size, and zone-by-zone Tight / Ideal / Loose ease metrics.
class SizingEngine {
  static double cmToIn(double cm) => (cm / 2.54);
  static double kgToLb(double kg) => (kg * 2.20462);

  static String formatLength(double cm, String unit) {
    if (unit == 'in') return '${cmToIn(cm).toStringAsFixed(1)} in';
    return '${cm.toStringAsFixed(cm % 1 == 0 ? 0 : 1)} cm';
  }

  static String formatWeight(double kg, String unit) {
    if (unit == 'in') return '${kgToLb(kg).round()} lb';
    return '${kg.round()} kg';
  }

  static double _rangeDelta(double val, List<double> range) {
    if (val >= range[0] && val <= range[1]) return 0;
    return val < range[0] ? val - range[0] : val - range[1];
  }

  static EaseZone _easeStatus(double val, List<double> range, double garmentEase) {
    final mid = (range[0] + range[1]) / 2;
    final diff = val - mid - garmentEase * 0.15;
    final halfSpan = (range[1] - range[0]) / 2 + 1.5;
    final norm = (diff / (halfSpan * 2.2)).clamp(-1.0, 1.0);
    if (norm > 0.55) return EaseZone(norm: norm, label: 'Snug / Tight', tone: 'tight');
    if (norm > 0.25) return EaseZone(norm: norm, label: 'Fitted', tone: 'fitted');
    if (norm < -0.55) return EaseZone(norm: norm, label: 'Relaxed / Loose', tone: 'loose');
    if (norm < -0.25) return EaseZone(norm: norm, label: 'Easy Room', tone: 'easy');
    return EaseZone(norm: norm, label: 'Ideal Fit', tone: 'ideal');
  }

  static FitRecommendation recommend(BodyProfile profile, String chartType, {Product? product}) {
    final rows = CatalogData.sizeCharts[chartType] ?? CatalogData.sizeCharts['tops']!;
    final label = CatalogData.chartLabels[chartType] ?? 'Garments';

    final prefShift = profile.fitPref == 'snug'
        ? -0.45
        : profile.fitPref == 'relaxed'
            ? 0.55
            : 0.0;
    final cutShift = product == null
        ? 0.0
        : product.fit == 'Slim'
            ? 0.25
            : product.fit == 'Relaxed'
                ? -0.18
                : 0.0;
    final totalShift = prefShift + cutShift;

    final Map<String, double> weights = chartType == 'bottoms'
        ? {'chest': 0.05, 'waist': 0.42, 'hip': 0.36, 'shoulder': 0.02, 'height': 0.08, 'weight': 0.07}
        : chartType == 'dresses'
            ? {'chest': 0.30, 'waist': 0.32, 'hip': 0.26, 'shoulder': 0.04, 'height': 0.04, 'weight': 0.04}
            : chartType == 'outerwear'
                ? {'chest': 0.36, 'waist': 0.16, 'hip': 0.12, 'shoulder': 0.22, 'height': 0.07, 'weight': 0.07}
                : {'chest': 0.38, 'waist': 0.20, 'hip': 0.10, 'shoulder': 0.18, 'height': 0.07, 'weight': 0.07};

    final scored = <MapEntry<int, double>>[];
    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      final penalty =
          _rangeDelta(profile.chest, r.chest).abs() * weights['chest']! * 2.1 +
          _rangeDelta(profile.waist, r.waist).abs() * weights['waist']! * 2.1 +
          _rangeDelta(profile.hip, r.hip).abs() * weights['hip']! * 1.9 +
          _rangeDelta(profile.shoulder, r.shoulder).abs() * weights['shoulder']! * 2.6 +
          _rangeDelta(profile.height, r.height).abs() * 0.45 * weights['height']! * 1.2 +
          _rangeDelta(profile.weight, r.weight).abs() * 0.55 * weights['weight']! * 1.3;
      scored.add(MapEntry(i, penalty));
    }

    scored.sort((a, b) => a.value.compareTo(b.value));
    int bestIdx = scored.first.key;
    double bestPenalty = scored.first.value;

    if (totalShift >= 0.45 && bestIdx < rows.length - 1) {
      bestIdx++;
      bestPenalty = (bestPenalty * 1.08).clamp(0.6, 12.0);
    } else if (totalShift <= -0.4 && bestIdx > 0) {
      bestIdx--;
      bestPenalty = (bestPenalty * 1.08).clamp(0.6, 12.0);
    }

    SizeChartRow bestRow = rows[bestIdx];
    if (product != null && !product.sizes.contains(bestRow.size)) {
      final avail = rows.where((r) => product.sizes.contains(r.size)).toList();
      if (avail.isNotEmpty) {
        bestRow = avail.last;
        bestIdx = rows.indexOf(bestRow);
        bestPenalty += 2;
      }
    }

    final confidence = (97 - bestPenalty * 2.9).round().clamp(72, 98);
    final ease = product?.garmentEase ?? const {'chest': 5.0, 'waist': 4.0, 'hip': 5.0};

    final zones = <String, EaseZone>{
      'chest': _easeStatus(profile.chest, bestRow.chest, ease['chest'] ?? 5),
      'waist': _easeStatus(profile.waist, bestRow.waist, ease['waist'] ?? 4),
      'hip': _easeStatus(profile.hip, bestRow.hip, ease['hip'] ?? 5),
      'shoulder': _easeStatus(profile.shoulder, bestRow.shoulder, 1.5),
    };

    final altSize = bestIdx < rows.length - 1 && profile.fitPref != 'snug'
        ? rows[bestIdx + 1].size
        : bestIdx > 0
            ? rows[bestIdx - 1].size
            : null;

    String reason = 'Matched to chest (${profile.chest.round()} cm), waist (${profile.waist.round()} cm), and ${profile.fitPref} feel.';
    if (chartType == 'bottoms') {
      reason = 'Prioritizes waist (${profile.waist.round()} cm) and hips (${profile.hip.round()} cm) for zero gapping.';
    } else if (chartType == 'outerwear') {
      reason = 'Leaves layering room across shoulders (${profile.shoulder} cm) and chest.';
    } else if (chartType == 'dresses') {
      reason = 'Balanced across bust (${profile.chest.round()} cm), waist, and hip drape.';
    }

    return FitRecommendation(
      size: bestRow.size,
      row: bestRow,
      confidence: confidence,
      altSize: altSize,
      zones: zones,
      reason: reason,
      chartLabel: label,
      chartRows: rows,
    );
  }

  static Map<String, EaseZone> evaluateSize(BodyProfile profile, String chartType, String selectedSize, Product product) {
    final rows = CatalogData.sizeCharts[chartType] ?? CatalogData.sizeCharts['tops']!;
    final row = rows.firstWhere((r) => r.size == selectedSize, orElse: () => rows[2]);
    final ease = product.garmentEase;
    return {
      'chest': _easeStatus(profile.chest, row.chest, ease['chest'] ?? 5),
      'waist': _easeStatus(profile.waist, row.waist, ease['waist'] ?? 4),
      'hip': _easeStatus(profile.hip, row.hip, ease['hip'] ?? 5),
      'shoulder': _easeStatus(profile.shoulder, row.shoulder, 1.5),
    };
  }
}
