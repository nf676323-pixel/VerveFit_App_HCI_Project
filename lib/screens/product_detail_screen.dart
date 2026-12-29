import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'bag_screen.dart';
import 'size_guide_screen.dart';

/// Screen 5 — Product Details with Personalized Fit Recommendation & Ease Meter
class ProductDetailScreen extends StatefulWidget {
  final AppState appState;
  final Product product;

  const ProductDetailScreen({super.key, required this.appState, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _color;
  late String _size;

  @override
  void initState() {
    super.initState();
    _color = widget.product.colors.first.name;
    _size = SizingEngine.recommend(
      widget.appState.activeProfile,
      widget.product.chartType,
      product: widget.product,
    ).size;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final s = widget.appState;
    final rec = SizingEngine.recommend(s.activeProfile, p.chartType, product: p);
    final zones = SizingEngine.evaluateSize(s.activeProfile, p.chartType, _size, p);
    final wished = s.isWishlisted(p.id);
    final isRec = _size == rec.size;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            backgroundColor: VerveTheme.bg,
            actions: [
              IconButton(
                icon: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: Icon(wished ? Icons.favorite : Icons.favorite_border, color: wished ? VerveTheme.danger : VerveTheme.ink),
                ),
                onPressed: () {
                  final added = s.toggleWishlist(p.id);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(added ? 'Saved to wishlist' : 'Removed from wishlist')),
                  );
                },
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(p.image, fit: BoxFit.cover),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusPill(text: '★ ${rec.confidence}% Match • Size ${rec.size}', bg: Colors.white.withOpacity(0.94)),
                        StatusPill(text: '${p.trueToSizePct}% True to Size', bg: Colors.white.withOpacity(0.94), fg: VerveTheme.ink),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${p.category.toUpperCase()} • ${p.fit} Cut', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: VerveTheme.inkMuted)),
                      Row(children: [
                        const Icon(Icons.star_rounded, color: Color(0xFFD98A2B), size: 17),
                        Text(' ${p.rating} (${p.reviews})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(p.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, height: 1.15)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('\$${p.price.round()}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      if (p.compareAt != null) ...[
                        const SizedBox(width: 8),
                        Text('\$${p.compareAt!.round()}', style: const TextStyle(fontSize: 15, color: VerveTheme.inkMuted, decoration: TextDecoration.lineThrough)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Personalized Fit Card
                  Card(
                    color: VerveTheme.primarySoft,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          ConfidenceRing(percent: rec.confidence, size: 50),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('RECOMMENDED: SIZE ${rec.size}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: VerveTheme.primary)),
                                const SizedBox(height: 2),
                                Text(rec.reason, style: const TextStyle(fontSize: 11.5, color: VerveTheme.inkSecondary)),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SizeGuideScreen(appState: s, linkedProduct: p),
                              ),
                            ),
                            child: const Text('Tune Fit'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Color Selection
                  Text('Color: $_color', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: p.colors.map((c) {
                      final active = _color == c.name;
                      return ChoiceChip(
                        avatar: CircleAvatar(backgroundColor: Color(c.hex), radius: 8),
                        label: Text(c.name),
                        selected: active,
                        onSelected: (_) => setState(() => _color = c.name),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Size Selection with live feedback
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text('Size: $_size  ', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          if (!isRec)
                            const StatusPill(text: 'Differs from rec', bg: VerveTheme.warningBg, fg: VerveTheme.warning)
                          else
                            const StatusPill(text: '★ Best Fit'),
                        ],
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => SizeGuideScreen(appState: s, linkedProduct: p)),
                        ),
                        child: const Text('Size Guide'),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: p.sizes.map((sz) {
                      final active = _size == sz;
                      return ChoiceChip(
                        label: Text(sz == rec.size ? '$sz ★' : sz),
                        selected: active,
                        selectedColor: VerveTheme.primary,
                        labelStyle: TextStyle(color: active ? Colors.white : VerveTheme.ink, fontWeight: FontWeight.w700),
                        onSelected: (_) => setState(() => _size = sz),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  EaseMeterCard(zones: zones, title: 'Predicted Fit Ease — Size $_size'),
                  const SizedBox(height: 16),

                  Text(p.description, style: const TextStyle(fontSize: 13.5, color: VerveTheme.inkSecondary, height: 1.5)),
                  const SizedBox(height: 10),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Fabric & Care Instructions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    children: [
                      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.layers_outlined), title: const Text('Material'), subtitle: Text(p.fabric)),
                      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.local_laundry_service_outlined), title: const Text('Care'), subtitle: Text(p.care)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: VerveTheme.border))),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text('Add Size $_size to Bag — \$${p.price.round()}'),
            onPressed: () {
              s.addToCart(p.id, _color, _size);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added ${p.name} (Size $_size)'),
                  action: SnackBarAction(
                    label: 'VIEW BAG',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BagScreen(appState: s, showBack: true)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
