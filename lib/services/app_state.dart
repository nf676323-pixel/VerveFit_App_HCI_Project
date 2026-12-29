import 'dart:math';
import 'package:flutter/foundation.dart';
import '../data/catalog_data.dart';
import '../models/models.dart';
import 'sizing_engine.dart';

/// Centralized Reactive App State (ChangeNotifier)
/// Manages Auth, Body Profiles, Wishlist, Bag, Promo Codes, Orders & Accessibility
class AppState extends ChangeNotifier {
  bool signedIn = true;
  String userName = 'Maya Lin';
  String userEmail = 'maya.lin@vervefit.store';

  List<BodyProfile> profiles = CatalogData.defaultProfiles();
  String activeProfileId = 'prof-primary';

  List<String> wishlist = ['vf-009', 'vf-017', 'vf-018', 'vf-024'];
  List<CartItem> cart = [
    CartItem(id: 'c-seed-1', productId: 'vf-009', color: 'Oatmeal Heather', size: 'M', qty: 1),
    CartItem(id: 'c-seed-2', productId: 'vf-013', color: 'Charcoal', size: 'L', qty: 1), // Intentional mismatch demo for HCI warning!
  ];
  String promoCode = '';
  List<StoreOrder> orders = CatalogData.defaultOrders();
  List<String> recentSearches = ['Cashmere', 'Emerald blazer', 'Linen', 'Slip dress', 'Activewear'];

  // Inclusive HCI Accessibility Preferences
  String unit = 'cm'; // cm or in
  bool highContrast = false;
  bool largeText = false;
  bool reducedMotion = false;

  BodyProfile get activeProfile => profiles.firstWhere(
        (p) => p.id == activeProfileId,
        orElse: () => profiles.first,
      );

  int get cartCount => cart.fold(0, (sum, c) => sum + c.qty);

  double get subtotal {
    double s = 0;
    for (final c in cart) {
      final p = CatalogData.products.firstWhere((x) => x.id == c.productId);
      s += p.price * c.qty;
    }
    return s;
  }

  double get discount {
    final code = promoCode.trim().toUpperCase();
    if (code == 'VERVE10' || code == 'FIT10') return (subtotal * 0.10).roundToDouble();
    if (code == 'WELCOME15') return (subtotal * 0.15).roundToDouble();
    return 0;
  }

  double get shipping => subtotal == 0 ? 0 : (subtotal - discount >= CatalogData.freeShippingThreshold ? 0 : 12);
  double get total => max(0, subtotal - discount + shipping);
  double get remainingForFree => max(0, CatalogData.freeShippingThreshold - (subtotal - discount));

  Product productById(String id) => CatalogData.products.firstWhere(
        (p) => p.id == id,
        orElse: () => CatalogData.products.first,
      );

  bool isWishlisted(String id) => wishlist.contains(id);

  void signIn(String email, {String? name}) {
    signedIn = true;
    userEmail = email;
    userName = (name != null && name.trim().isNotEmpty) ? name.trim() : 'Maya Lin';
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    notifyListeners();
  }

  void setActiveProfile(String id) {
    if (profiles.any((p) => p.id == id)) {
      activeProfileId = id;
      notifyListeners();
    }
  }

  void saveProfile(BodyProfile profile) {
    final idx = profiles.indexWhere((p) => p.id == profile.id);
    if (idx >= 0) {
      profiles[idx] = profile;
    } else {
      profiles.add(profile);
    }
    activeProfileId = profile.id;
    notifyListeners();
  }

  void deleteProfile(String id) {
    if (profiles.length <= 1) return;
    profiles.removeWhere((p) => p.id == id);
    if (activeProfileId == id) activeProfileId = profiles.first.id;
    notifyListeners();
  }

  bool toggleWishlist(String productId) {
    if (wishlist.contains(productId)) {
      wishlist.remove(productId);
      notifyListeners();
      return false;
    } else {
      wishlist.insert(0, productId);
      notifyListeners();
      return true;
    }
  }

  void addToCart(String productId, String color, String size, {int qty = 1}) {
    final existing = cart.where((c) => c.productId == productId && c.color == color && c.size == size);
    if (existing.isNotEmpty) {
      existing.first.qty += qty;
    } else {
      cart.add(CartItem(
        id: 'c-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(999)}',
        productId: productId,
        color: color,
        size: size,
        qty: qty,
      ));
    }
    notifyListeners();
  }

  void updateCartQty(String cartItemId, int delta) {
    final item = cart.firstWhere((c) => c.id == cartItemId);
    item.qty = (item.qty + delta).clamp(1, 10);
    notifyListeners();
  }

  void updateCartSize(String cartItemId, String newSize) {
    final item = cart.firstWhere((c) => c.id == cartItemId);
    item.size = newSize;
    notifyListeners();
  }

  CartItem removeCartItem(String cartItemId) {
    final idx = cart.indexWhere((c) => c.id == cartItemId);
    final removed = cart.removeAt(idx);
    notifyListeners();
    return removed;
  }

  void restoreCartItem(CartItem item) {
    cart.add(item);
    notifyListeners();
  }

  bool applyPromo(String code) {
    promoCode = code.trim().toUpperCase();
    notifyListeners();
    return promoCode == 'VERVE10' || promoCode == 'FIT10' || promoCode == 'WELCOME15';
  }

  void addRecentSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    recentSearches.removeWhere((e) => e.toLowerCase() == q.toLowerCase());
    recentSearches.insert(0, q);
    if (recentSearches.length > 6) recentSearches.removeLast();
    notifyListeners();
  }

  StoreOrder placeOrder({
    required String address,
    required String deliveryMethod,
    required String paymentMethod,
  }) {
    final prof = activeProfile;
    final ship = deliveryMethod.contains('Express') ? 18.0 : shipping;
    final orderId = 'VF-2026-${9200 + Random().nextInt(790)}';
    final items = cart.map((c) {
      final p = productById(c.productId);
      final rec = SizingEngine.recommend(prof, p.chartType, product: p);
      return OrderItem(
        productId: p.id,
        name: p.name,
        color: c.color,
        size: c.size,
        recommendedSize: rec.size,
        fitScore: c.size == rec.size ? rec.confidence : max(64, rec.confidence - 14),
        qty: c.qty,
        price: p.price,
        image: p.image,
      );
    }).toList();

    final order = StoreOrder(
      id: orderId,
      date: DateTime.now().toIso8601String().substring(0, 10),
      status: 'Ordered',
      step: 1,
      total: subtotal - discount + ship,
      shipping: ship,
      discount: discount,
      deliveryMethod: deliveryMethod,
      paymentMethod: paymentMethod,
      address: address,
      items: items,
    );
    orders.insert(0, order);
    cart.clear();
    promoCode = '';
    notifyListeners();
    return order;
  }

  void requestExchange(String orderId, String productId, String oldSize, String newSize, String reason) {
    final order = orders.firstWhere((o) => o.id == orderId);
    final item = order.items.firstWhere((i) => i.productId == productId && i.size == oldSize);
    item.size = newSize;
    item.exchangeNote = 'Exchanged $oldSize → $newSize ($reason)';
    notifyListeners();
  }

  void setUnit(String newUnit) {
    unit = newUnit;
    for (final p in profiles) {
      p.unit = newUnit;
    }
    notifyListeners();
  }

  void toggleHighContrast(bool v) {
    highContrast = v;
    notifyListeners();
  }

  void toggleLargeText(bool v) {
    largeText = v;
    notifyListeners();
  }

  void toggleReducedMotion(bool v) {
    reducedMotion = v;
    notifyListeners();
  }

  void resetDemo() {
    profiles = CatalogData.defaultProfiles();
    activeProfileId = 'prof-primary';
    wishlist = ['vf-009', 'vf-017', 'vf-018', 'vf-024'];
    cart = [
      CartItem(id: 'c-seed-1', productId: 'vf-009', color: 'Oatmeal Heather', size: 'M', qty: 1),
      CartItem(id: 'c-seed-2', productId: 'vf-013', color: 'Charcoal', size: 'L', qty: 1),
    ];
    promoCode = '';
    orders = CatalogData.defaultOrders();
    highContrast = false;
    largeText = false;
    reducedMotion = false;
    notifyListeners();
  }
}
