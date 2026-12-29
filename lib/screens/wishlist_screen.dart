import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'bag_screen.dart';
import 'product_detail_screen.dart';

/// Screen 9 — Saved Wishlist Grid with Move to Bag & Undo SnackBar
class WishlistScreen extends StatelessWidget {
  final AppState appState;
  const WishlistScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (ctx, _) {
        final items = appState.wishlist.map((id) => appState.productById(id)).toList();
        return Scaffold(
          appBar: AppBar(title: Text('Saved Wishlist (${items.length})')),
          body: items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.favorite_border_rounded, size: 52, color: VerveTheme.inkMuted),
                      SizedBox(height: 10),
                      Text('Your wishlist is empty', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('Tap the heart icon on any garment to save it.', style: TextStyle(color: VerveTheme.inkMuted)),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final p = items[i];
                    final rec = SizingEngine.recommend(appState.activeProfile, p.chartType, product: p);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => ProductDetailScreen(appState: appState, product: p)),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(p.image, fit: BoxFit.cover),
                                  Positioned(
                                    left: 7,
                                    bottom: 7,
                                    child: StatusPill(text: 'Fit: ${rec.size} • ${rec.confidence}%', bg: Colors.white.withOpacity(0.94)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(9),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                                Text('\$${p.price.round()}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                                const SizedBox(height: 6),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 8)),
                                    onPressed: () {
                                      appState.addToCart(p.id, p.colors.first.name, rec.size);
                                      appState.toggleWishlist(p.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Moved ${p.name} (Size ${rec.size}) to bag'),
                                          action: SnackBarAction(
                                            label: 'OPEN BAG',
                                            onPressed: () => Navigator.of(context).push(
                                              MaterialPageRoute(builder: (_) => BagScreen(appState: appState, showBack: true)),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text('Move (${rec.size})', style: const TextStyle(fontSize: 12)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
