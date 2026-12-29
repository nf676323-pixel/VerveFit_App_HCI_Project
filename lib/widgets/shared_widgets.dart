import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';

/// Shared Reusable UI Components Following Material 3 & HCI Guidelines
class ConfidenceRing extends StatelessWidget {
  final int percent;
  final double size;
  final String? centerText;

  const ConfidenceRing({super.key, required this.percent, this.size = 48, this.centerText});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${percent}% fit match confidence',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: percent / 100.0,
              strokeWidth: size > 54 ? 5.5 : 4.2,
              backgroundColor: const Color(0xFFD5E1DA),
              color: VerveTheme.primary,
            ),
            Text(
              centerText ?? '$percent%',
              style: TextStyle(
                fontSize: size > 54 ? 14 : 11,
                fontWeight: FontWeight.w800,
                color: VerveTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EaseMeterCard extends StatelessWidget {
  final Map<String, EaseZone> zones;
  final String title;

  const EaseMeterCard({super.key, required this.zones, this.title = 'Predicted Fit Ease'});

  @override
  Widget build(BuildContext context) {
    const entries = [
      {'k': 'chest', 'l': 'Chest / Bust'},
      {'k': 'waist', 'l': 'Waist'},
      {'k': 'hip', 'l': 'Hips'},
      {'k': 'shoulder', 'l': 'Shoulders'},
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...entries.map((e) {
              final z = zones[e['k']]!;
              final frac = ((z.norm + 1) / 2).clamp(0.06, 0.94);
              final col = z.tone == 'tight'
                  ? VerveTheme.terracotta
                  : z.tone == 'loose'
                      ? VerveTheme.info
                      : VerveTheme.primary;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(e['l']!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (ctx, box) => Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.centerLeft,
                          children: [
                            Container(
                              height: 7,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFDCE6F6), Color(0xFFD5ECE0), Color(0xFFD5ECE0), Color(0xFFFCE5D8)],
                                ),
                              ),
                            ),
                            Positioned(
                              left: (box.maxWidth - 12) * frac,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: col,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 82,
                      child: Text(
                        z.label,
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: col),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const Padding(
              padding: EdgeInsets.only(left: 80, right: 82),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Loose', style: TextStyle(fontSize: 10, color: VerveTheme.inkMuted)),
                  Text('Ideal', style: TextStyle(fontSize: 10, color: VerveTheme.inkMuted)),
                  Text('Snug', style: TextStyle(fontSize: 10, color: VerveTheme.inkMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductTileCard extends StatelessWidget {
  final Product product;
  final AppState appState;
  final VoidCallback onTap;

  const ProductTileCard({
    super.key,
    required this.product,
    required this.appState,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final rec = SizingEngine.recommend(appState.activeProfile, product.chartType, product: product);
    final wished = appState.isWishlisted(product.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(product.image, fit: BoxFit.cover),
                  if (product.badge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          product.badge!,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: product.badge!.contains('Slim') ? VerveTheme.terracotta : VerveTheme.primary,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Semantics(
                      button: true,
                      label: wished ? 'Remove ${product.name} from wishlist' : 'Save ${product.name} to wishlist',
                      child: InkWell(
                        onTap: () {
                          final added = appState.toggleWishlist(product.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(added ? 'Saved to wishlist' : 'Removed from wishlist'),
                              action: SnackBarAction(
                                label: 'UNDO',
                                onPressed: () => appState.toggleWishlist(product.id),
                              ),
                            ),
                          );
                        },
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white.withOpacity(0.92),
                          child: Icon(
                            wished ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: wished ? VerveTheme.danger : VerveTheme.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 7,
                    right: 7,
                    bottom: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.94),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: VerveTheme.primary.withOpacity(0.15)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Fit: ${rec.size}',
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: VerveTheme.primary),
                          ),
                          Text(
                            '${rec.confidence}%',
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: VerveTheme.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${product.category.toUpperCase()} • ${product.fit}',
                    style: const TextStyle(fontSize: 9.5, color: VerveTheme.inkMuted, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.25),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text('\$${product.price.round()}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                          if (product.compareAt != null) ...[
                            const SizedBox(width: 5),
                            Text(
                              '\$${product.compareAt!.round()}',
                              style: const TextStyle(fontSize: 11, color: VerveTheme.inkMuted, decoration: TextDecoration.lineThrough),
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 13, color: Color(0xFFD98A2B)),
                          Text('${product.rating}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const StatusPill({super.key, required this.text, this.bg = VerveTheme.primarySoft, this.fg = VerveTheme.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}
