import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';

/// CustomPainter Virtual Body Silhouette Visualizer
/// Smoothly adapts proportions based on Chest, Waist, Hip, Shoulder, and Body Shape
class SilhouettePreview extends StatelessWidget {
  final BodyProfile profile;
  final String unit;
  final String activeZone; // chest, waist, hip, shoulder, or ''

  const SilhouettePreview({
    super.key,
    required this.profile,
    this.unit = 'cm',
    this.activeZone = '',
  });

  @override
  Widget build(BuildContext context) {
    final semantic = 'Virtual body silhouette showing chest '
        '${SizingEngine.formatLength(profile.chest, unit)}, waist '
        '${SizingEngine.formatLength(profile.waist, unit)}, hips '
        '${SizingEngine.formatLength(profile.hip, unit)}, and shoulder '
        '${SizingEngine.formatLength(profile.shoulder, unit)}.';
    return Semantics(
      label: semantic,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            colors: [Colors.white, Color(0xFFF3EFE8)],
            radius: 0.9,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: VerveTheme.border),
        ),
        child: Column(
          children: [
            Text(
              'LIVE PROPORTIONAL SILHOUETTE',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: VerveTheme.inkMuted,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 235,
              width: 240,
              child: CustomPaint(
                painter: _SilhouettePainter(
                  profile: profile,
                  unit: unit,
                  activeZone: activeZone,
                ),
              ),
            ),
            Text(
              'Height: ${SizingEngine.formatLength(profile.height, unit)}  •  Shape: ${profile.bodyShape}',
              style: TextStyle(fontSize: 11, color: VerveTheme.inkSecondary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  final BodyProfile profile;
  final String unit;
  final String activeZone;

  _SilhouettePainter({required this.profile, required this.unit, required this.activeZone});

  String _fmt(double cm) =>
      unit == 'in' ? '${SizingEngine.cmToIn(cm).toStringAsFixed(1)}"' : '${cm.round()}cm';

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final shape = profile.bodyShape;
    final sBonus = shape == 'broad' ? 4.0 : shape == 'pear' ? -3.0 : 0.0;
    final hBonus = shape == 'pear' ? 5.0 : shape == 'hourglass' ? 3.0 : 0.0;
    final wBonus = shape == 'hourglass' ? -4.0 : shape == 'athletic' ? -2.0 : 0.0;

    final shHalf = (((profile.shoulder + sBonus) / 44.0) * 40.0).clamp(30.0, 56.0);
    final chHalf = ((profile.chest / 96.0) * 34.0).clamp(26.0, 52.0);
    final waHalf = (((profile.waist + wBonus) / 80.0) * 28.0).clamp(22.0, 48.0);
    final hiHalf = (((profile.hip + hBonus) / 102.0) * 36.0).clamp(28.0, 56.0);

    // Subtle measurement guide grid
    final gridPaint = Paint()
      ..color = const Color(0xFFE5DFD5)
      ..strokeWidth = 1;
    for (final y in [58.0, 86.0, 118.0, 152.0]) {
      canvas.drawLine(Offset(14, y), Offset(size.width - 14, y), gridPaint);
    }

    // Body Fill
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFD5E4DB), Color(0xFFBACFC2)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final strokePaint = Paint()
      ..color = VerveTheme.primary.withOpacity(0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Head
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, 24), width: 28, height: 34), bodyPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, 24), width: 28, height: 34), strokePaint);

    // Torso & legs path
    final p = Path()
      ..moveTo(cx - 10, 42)
      ..cubicTo(cx - 10, 50, cx - shHalf + 6, 52, cx - shHalf, 60)
      ..cubicTo(cx - shHalf - 6, 72, cx - shHalf - 8, 108, cx - shHalf - 4, 138)
      ..lineTo(cx - shHalf + 6, 136)
      ..lineTo(cx - chHalf - 2, 86)
      ..cubicTo(cx - chHalf, 98, cx - waHalf, 110, cx - waHalf, 118)
      ..cubicTo(cx - waHalf, 132, cx - hiHalf, 140, cx - hiHalf, 154)
      ..cubicTo(cx - hiHalf, 178, cx - hiHalf + 8, 200, cx - 18, 228)
      ..lineTo(cx - 8, 228)
      ..lineTo(cx - 3, 172)
      ..quadraticBezierTo(cx, 166, cx + 3, 172)
      ..lineTo(cx + 8, 228)
      ..lineTo(cx + 18, 228)
      ..cubicTo(cx + hiHalf - 8, 200, cx + hiHalf, 178, cx + hiHalf, 154)
      ..cubicTo(cx + hiHalf, 140, cx + waHalf, 132, cx + waHalf, 118)
      ..cubicTo(cx + waHalf, 110, cx + chHalf, 98, cx + chHalf + 2, 86)
      ..lineTo(cx + shHalf - 6, 136)
      ..lineTo(cx + shHalf + 4, 138)
      ..cubicTo(cx + shHalf + 8, 108, cx + shHalf + 6, 72, cx + shHalf, 60)
      ..cubicTo(cx + shHalf - 6, 52, cx + 10, 50, cx + 10, 42)
      ..close();

    canvas.drawPath(p, bodyPaint);
    canvas.drawPath(p, strokePaint);

    // Draw highlighted measurement lines + pill labels
    _drawGuide(canvas, cx, 58, shHalf, 'shoulder', 'SH ${_fmt(profile.shoulder)}', true, size.width);
    _drawGuide(canvas, cx, 86, chHalf, 'chest', 'CH ${_fmt(profile.chest)}', false, size.width);
    _drawGuide(canvas, cx, 118, waHalf, 'waist', 'WA ${_fmt(profile.waist)}', true, size.width);
    _drawGuide(canvas, cx, 152, hiHalf, 'hip', 'HP ${_fmt(profile.hip)}', false, size.width);
  }

  void _drawGuide(
    Canvas canvas,
    double cx,
    double y,
    double half,
    String zone,
    String label,
    bool rightSide,
    double maxWidth,
  ) {
    final isAct = activeZone == zone;
    final col = isAct ? VerveTheme.terracotta : VerveTheme.primary;
    final lp = Paint()
      ..color = col
      ..strokeWidth = isAct ? 2.5 : 1.6;
    canvas.drawLine(Offset(cx - half, y), Offset(cx + half, y), lp);
    canvas.drawCircle(Offset(cx - half, y), 3.2, Paint()..color = col);
    canvas.drawCircle(Offset(cx + half, y), 3.2, Paint()..color = col);

    final pillW = 54.0;
    final pillX = rightSide ? maxWidth - pillW - 2 : 2.0;
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(pillX, y - 9, pillW, 18), const Radius.circular(9));
    canvas.drawRRect(rrect, Paint()..color = col);

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pillX + (pillW - tp.width) / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter old) =>
      old.activeZone != activeZone ||
      old.unit != unit ||
      old.profile.chest != profile.chest ||
      old.profile.waist != profile.waist ||
      old.profile.hip != profile.hip ||
      old.profile.shoulder != profile.shoulder ||
      old.profile.bodyShape != profile.bodyShape;
}
