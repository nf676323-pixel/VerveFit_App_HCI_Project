class GarmentColor {
  final String name;
  final int hex;
  const GarmentColor(this.name, this.hex);
}

class Product {
  final String id;
  final String name;
  final String category; // tops, outerwear, knitwear, bottoms, dresses, activewear
  final String chartType; // tops, outerwear, bottoms, dresses
  final double price;
  final double? compareAt;
  final String fit; // Slim, Regular, Relaxed
  final double rating;
  final int reviews;
  final int trueToSizePct;
  final String image;
  final List<GarmentColor> colors;
  final List<String> sizes;
  final String? badge;
  final String fabric;
  final String care;
  final String description;
  final Map<String, double> garmentEase;
  final bool featured;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.chartType,
    required this.price,
    this.compareAt,
    required this.fit,
    required this.rating,
    required this.reviews,
    required this.trueToSizePct,
    required this.image,
    required this.colors,
    required this.sizes,
    this.badge,
    required this.fabric,
    required this.care,
    required this.description,
    required this.garmentEase,
    this.featured = false,
  });
}

class SizeChartRow {
  final String size;
  final List<double> chest;
  final List<double> waist;
  final List<double> hip;
  final List<double> shoulder;
  final List<double> height;
  final List<double> weight;

  const SizeChartRow({
    required this.size,
    required this.chest,
    required this.waist,
    required this.hip,
    required this.shoulder,
    required this.height,
    required this.weight,
  });
}

class BodyProfile {
  final String id;
  final String name;
  final String role;
  String unit; // cm or in
  double height;
  double weight;
  double chest;
  double waist;
  double hip;
  double shoulder;
  String bodyShape; // straight, athletic, hourglass, pear, broad
  String fitPref; // snug, regular, relaxed
  String updatedAt;

  BodyProfile({
    required this.id,
    required this.name,
    required this.role,
    this.unit = 'cm',
    required this.height,
    required this.weight,
    required this.chest,
    required this.waist,
    required this.hip,
    required this.shoulder,
    this.bodyShape = 'straight',
    this.fitPref = 'regular',
    required this.updatedAt,
  });

  BodyProfile copyWith({
    String? id,
    String? name,
    String? role,
    String? unit,
    double? height,
    double? weight,
    double? chest,
    double? waist,
    double? hip,
    double? shoulder,
    String? bodyShape,
    String? fitPref,
    String? updatedAt,
  }) {
    return BodyProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      unit: unit ?? this.unit,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      hip: hip ?? this.hip,
      shoulder: shoulder ?? this.shoulder,
      bodyShape: bodyShape ?? this.bodyShape,
      fitPref: fitPref ?? this.fitPref,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class EaseZone {
  final double norm; // -1 loose .. 0 ideal .. +1 tight
  final String label;
  final String tone; // loose, easy, ideal, fitted, tight

  const EaseZone({required this.norm, required this.label, required this.tone});
}

class FitRecommendation {
  final String size;
  final SizeChartRow row;
  final int confidence;
  final String? altSize;
  final Map<String, EaseZone> zones;
  final String reason;
  final String chartLabel;
  final List<SizeChartRow> chartRows;

  const FitRecommendation({
    required this.size,
    required this.row,
    required this.confidence,
    required this.altSize,
    required this.zones,
    required this.reason,
    required this.chartLabel,
    required this.chartRows,
  });
}

class CartItem {
  final String id;
  final String productId;
  final String color;
  String size;
  int qty;

  CartItem({
    required this.id,
    required this.productId,
    required this.color,
    required this.size,
    this.qty = 1,
  });
}

class OrderItem {
  final String productId;
  final String name;
  final String color;
  String size;
  final String recommendedSize;
  final int fitScore;
  final int qty;
  final double price;
  final String image;
  String? exchangeNote;

  OrderItem({
    required this.productId,
    required this.name,
    required this.color,
    required this.size,
    required this.recommendedSize,
    required this.fitScore,
    required this.qty,
    required this.price,
    required this.image,
    this.exchangeNote,
  });
}

class StoreOrder {
  final String id;
  final String date;
  final String status; // Ordered, Packed, Shipped, Delivered
  final int step;
  final double total;
  final double shipping;
  final double discount;
  final String deliveryMethod;
  final String paymentMethod;
  final String address;
  final List<OrderItem> items;

  StoreOrder({
    required this.id,
    required this.date,
    required this.status,
    required this.step,
    required this.total,
    required this.shipping,
    required this.discount,
    required this.deliveryMethod,
    required this.paymentMethod,
    required this.address,
    required this.items,
  });
}
