class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.barcode,
    required this.name,
    required this.category,
    required this.priceUsd,
    required this.stock,
    this.imageUrl,
  });

  final String id;
  final String sku;
  final String barcode;
  final String name;
  final String category;
  final double priceUsd;
  final int stock;
  final String? imageUrl;

  bool get isLowStock => stock > 0 && stock <= 10;
  bool get isOutOfStock => stock <= 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    int toInt(dynamic value) {
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    return Product(
      id: json['id']?.toString() ?? '',
      sku: (json['sku'] ?? '').toString(),
      barcode: (json['barcode'] ?? '').toString(),
      name: (json['name'] ?? 'Producto').toString(),
      category: (json['category'] ?? 'General').toString(),
      priceUsd: toDouble(json['price_usd'] ?? json['priceUsd']),
      stock: toInt(json['stock']),
      imageUrl: json['image_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'barcode': barcode,
        'name': name,
        'category': category,
        'price_usd': priceUsd,
        'stock': stock,
        'image_url': imageUrl,
      };

  Product copyWith({
    String? id,
    String? sku,
    String? barcode,
    String? name,
    String? category,
    double? priceUsd,
    int? stock,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      category: category ?? this.category,
      priceUsd: priceUsd ?? this.priceUsd,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
