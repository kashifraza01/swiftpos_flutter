import 'dart:convert';

class PosProduct {
  final String id;
  final String sku;
  final String barcode;
  final String name;
  final String category;
  final double price;
  final int stock;
  final String imageUrl;

  const PosProduct({
    required this.id,
    required this.sku,
    required this.barcode,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.imageUrl,
  });

  bool get isLowStock => stock > 0 && stock <= 5;
  bool get isOutOfStock => stock <= 0;

  PosProduct copyWith({
    String? id,
    String? sku,
    String? barcode,
    String? name,
    String? category,
    double? price,
    int? stock,
    String? imageUrl,
  }) {
    return PosProduct(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'sku': sku,
    'barcode': barcode,
    'name': name,
    'category': category,
    'price': price,
    'stock': stock,
    'imageUrl': imageUrl,
  };

  factory PosProduct.fromMap(Map<String, dynamic> map) => PosProduct(
    id: map['id'],
    sku: map['sku'],
    barcode: map['barcode'],
    name: map['name'],
    category: map['category'],
    price: (map['price'] as num).toDouble(),
    stock: (map['stock'] as num).toInt(),
    imageUrl: map['imageUrl'] ?? '',
  );

  String toJson() => json.encode(toMap());
  factory PosProduct.fromJson(String src) =>
      PosProduct.fromMap(json.decode(src));
}
