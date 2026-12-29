import 'package:flutter/material.dart';
import '../data/catalog_data.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'body_profiles_screen.dart';
import 'product_detail_screen.dart';
import 'wishlist_screen.dart';

/// Screen 3 — Editorial Home Feed with Personalized Fit Pill & Category Chips
class HomeScreen extends StatelessWidget {
  final AppState appState;
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.appState, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final prof = appState.activeProfile;
    final rec = SizingEngine.recommend(prof, 'tops');
    final first = appState.userName.split(' ').first;
    final featured = CatalogData.products.where((p) => p.featured).toList();
    final newArrivals = CatalogData.products.skip(6).take(6).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hi, $first', style: const TextStyle(fontSize: 12, color: VerveTheme.inkMuted, fontWeight: FontWeight.w500)),
            const Text('VerveFit Studio', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          Semantics(
            button: true,
            label: 'Active body profile recommends size ${rec.size}. Tap to manage profiles.',
            child: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => BodyProfilesScreen(appState: appState)),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: VerveTheme.primarySoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.straighten_rounded, size: 15, color: VerveTheme.primary),
                    const SizedBox(width: 4),
                    Text('${rec.size} • ${rec.confidence}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: VerveTheme.primary)),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Wishlist',
            icon: Badge(
              isLabelVisible: appState.wishlist.isNotEmpty,
              label: Text('${appState.wishlist.length}'),
              backgroundColor: VerveTheme.primary,
              child: const Icon(Icons.favorite_border_rounded),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => WishlistScreen(appState: appState)),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Search Bar Trigger (Recognition over Recall)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onNavigateTab(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: VerveTheme.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded, color: VerveTheme.inkMuted, size: 20),
                  SizedBox(width: 10),
                  Text('Search 24 garments, cashmere, linen...', style: TextStyle(color: VerveTheme.inkMuted, fontSize: 13.5)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Signature Emerald Editorial Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [VerveTheme.primary, Color(0xFF1F4E3A)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'VIRTUAL FIT STUDIO',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFFE7D3A6), letterSpacing: 0.7),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Find your exact fit before buying.',
                        style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, height: 1.15),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Active profile: ${prof.height.round()} cm • ${prof.fitPref} fit',
                        style: const TextStyle(color: Color(0xFFD2E2D9), fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: VerveTheme.primary,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: () => onNavigateTab(2),
                        child: const Text('Try Fit Guide →', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: 3 / 4,
                      child: Image.asset('assets/img/prod-wool-blazer.png', fit: BoxFit.cover),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Category Quick Chips (6 categories)
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: CatalogData.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = CatalogData.categories[i];
                final active = i == 0;
                return ActionChip(
                  label: Text(c['label']!),
                  backgroundColor: active ? VerveTheme.primary : Colors.white,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : VerveTheme.inkSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  side: BorderSide(color: active ? VerveTheme.primary : VerveTheme.border),
                  onPressed: () => onNavigateTab(1),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Best Fit Picks Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Best Fit Picks', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              TextButton(onPressed: () => onNavigateTab(1), child: const Text('View All 24 →')),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.62,
            ),
            itemCount: featured.length,
            itemBuilder: (ctx, i) {
              final p = featured[i];
              return ProductTileCard(
                product: p,
                appState: appState,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ProductDetailScreen(appState: appState, product: p)),
                ),
              );
            },
          ),
          const SizedBox(height: 22),

          // New Season Arrivals Horizontal Carousel
          const Text('New This Season', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          SizedBox(
            height: 268,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: newArrivals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                final p = newArrivals[i];
                return SizedBox(
                  width: 168,
                  child: ProductTileCard(
                    product: p,
                    appState: appState,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(appState: appState, product: p)),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Trust Banner
          Card(
            color: VerveTheme.champagneSoft,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: const [
                  Icon(Icons.verified_user_outlined, color: VerveTheme.primary, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('30-Day Free Fit Guarantee', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        Text('Free exchanges both ways & 100% private on-device measurements.', style: TextStyle(fontSize: 12, color: VerveTheme.inkSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
