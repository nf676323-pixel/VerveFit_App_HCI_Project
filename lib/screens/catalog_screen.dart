import 'package:flutter/material.dart';
import '../data/catalog_data.dart';
import '../services/app_state.dart';
import '../services/sizing_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'product_detail_screen.dart';

/// Screen 4 — Full 24-Garment Search & Filter Catalog
class CatalogScreen extends StatefulWidget {
  final AppState appState;
  const CatalogScreen({super.key, required this.appState});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _category = 'all';
  String _fit = 'all';
  String _sort = 'featured';
  double _maxPrice = 340;

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final prof = s.activeProfile;
    final q = _searchCtrl.text.trim().toLowerCase();

    var list = CatalogData.products.where((p) {
      if (_category != 'all' && p.category != _category) return false;
      if (_fit != 'all' && p.fit != _fit) return false;
      if (p.price > _maxPrice) return false;
      if (q.isNotEmpty) {
        return p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.fit.toLowerCase().contains(q) ||
            p.fabric.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    if (_sort == 'price-asc') list.sort((a, b) => a.price.compareTo(b.price));
    if (_sort == 'price-desc') list.sort((a, b) => b.price.compareTo(a.price));
    if (_sort == 'best-fit') {
      list.sort((a, b) => SizingEngine.recommend(prof, b.chartType, product: b)
          .confidence
          .compareTo(SizingEngine.recommend(prof, a.chartType, product: a).confidence));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore 24 Garments'),
        actions: [
          IconButton(
            tooltip: 'Open filters',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              onSubmitted: (v) => s.addRecentSearch(v),
              decoration: InputDecoration(
                hintText: 'Search blazers, cashmere, activewear...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: q.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => _searchCtrl.clear()))
                    : null,
              ),
            ),
          ),
          // Recent Searches (Recognition > Recall)
          if (q.isEmpty)
            SizedBox(
              height: 34,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: s.recentSearches.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) => ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(s.recentSearches[i], style: const TextStyle(fontSize: 11.5)),
                  onPressed: () => setState(() => _searchCtrl.text = s.recentSearches[i]),
                ),
              ),
            ),
          const SizedBox(height: 8),
          // Category Chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: CatalogData.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = CatalogData.categories[i];
                final active = _category == c['id'];
                return ChoiceChip(
                  label: Text(c['label']!),
                  selected: active,
                  selectedColor: VerveTheme.primary,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : VerveTheme.inkSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _category = c['id']!),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${list.length} items matched to ${prof.name}', style: const TextStyle(fontSize: 12, color: VerveTheme.inkMuted, fontWeight: FontWeight.w600)),
                DropdownButton<String>(
                  value: _sort,
                  underline: const SizedBox(),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: VerveTheme.primary),
                  items: const [
                    DropdownMenuItem(value: 'featured', child: Text('Featured')),
                    DropdownMenuItem(value: 'best-fit', child: Text('Best Fit %')),
                    DropdownMenuItem(value: 'price-asc', child: Text('Price: Low')),
                    DropdownMenuItem(value: 'price-desc', child: Text('Price: High')),
                  ],
                  onChanged: (v) => setState(() => _sort = v!),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 48, color: VerveTheme.inkMuted),
                          const SizedBox(height: 10),
                          const Text('No garments match these filters', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () => setState(() {
                              _searchCtrl.clear();
                              _category = 'all';
                              _fit = 'all';
                              _maxPrice = 340;
                            }),
                            child: const Text('Reset All Filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final p = list[i];
                      return ProductTileCard(
                        product: p,
                        appState: s,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ProductDetailScreen(appState: s, product: p)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filter Collection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              const Text('Garment Cut', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['all', 'Slim', 'Regular', 'Relaxed'].map((f) => ChoiceChip(
                  label: Text(f == 'all' ? 'All Cuts' : '$f Fit'),
                  selected: _fit == f,
                  onSelected: (_) {
                    setModal(() => _fit = f);
                    setState(() {});
                  },
                )).toList(),
              ),
              const SizedBox(height: 14),
              Text('Max Price: \$${_maxPrice.round()}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              Slider(
                min: 40,
                max: 340,
                divisions: 15,
                value: _maxPrice,
                onChanged: (v) {
                  setModal(() => _maxPrice = v);
                  setState(() {});
                },
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
