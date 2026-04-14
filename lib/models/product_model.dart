/// Product Model
class Product {
  final String id;
  final String name;
  final String categoryId;
  final String? categoryName;
  final double currentPrice;
  final int stockQuantity;
  final DateTime? createdOnDate;
  final DateTime? updatedOnDate;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    this.categoryName,
    required this.currentPrice,
    required this.stockQuantity,
    this.createdOnDate,
    this.updatedOnDate,
  });

  /// Convert JSON to Product object
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      categoryName: json['categoryName'] as String?,
      currentPrice: _parseDouble(json['currentPrice']),
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      createdOnDate: json['createdOnDate'] != null
          ? DateTime.tryParse(json['createdOnDate'] as String)
          : null,
      updatedOnDate: json['updatedOnDate'] != null
          ? DateTime.tryParse(json['updatedOnDate'] as String)
          : null,
    );
  }

  /// Convert Product object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'currentPrice': currentPrice,
      'stockQuantity': stockQuantity,
      'createdOnDate': createdOnDate?.toIso8601String(),
      'updatedOnDate': updatedOnDate?.toIso8601String(),
    };
  }

  /// Create copy with modifications
  Product copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? categoryName,
    double? currentPrice,
    int? stockQuantity,
    DateTime? createdOnDate,
    DateTime? updatedOnDate,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      currentPrice: currentPrice ?? this.currentPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      createdOnDate: createdOnDate ?? this.createdOnDate,
      updatedOnDate: updatedOnDate ?? this.updatedOnDate,
    );
  }

  /// Check if product is in stock
  bool get isInStock => stockQuantity > 0;

  @override
  String toString() => 'Product(id: $id, name: $name, price: $currentPrice)';
}

/// Parse double from various JSON formats
double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
