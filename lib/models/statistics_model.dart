/// Sold Product Statistic Model
class SoldProductStat {
  final String productId;
  final String productName;
  final int quantitySold;
  final double totalRevenue;

  SoldProductStat({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.totalRevenue,
  });

  /// Convert JSON to SoldProductStat object
  factory SoldProductStat.fromJson(Map<String, dynamic> json) {
    return SoldProductStat(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantitySold: json['quantitySold'] as int? ?? 0,
      totalRevenue: _parseDouble(json['totalRevenue']),
    );
  }

  /// Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantitySold': quantitySold,
      'totalRevenue': totalRevenue,
    };
  }

  @override
  String toString() =>
      'SoldProductStat(product: $productName, qty: $quantitySold, revenue: $totalRevenue)';
}

/// Revenue by Product Statistic Model
class RevenueByProductStat {
  final String productId;
  final String productName;
  final int quantitySold;
  final double totalRevenue;

  RevenueByProductStat({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.totalRevenue,
  });

  /// Convert JSON to RevenueByProductStat object
  factory RevenueByProductStat.fromJson(Map<String, dynamic> json) {
    return RevenueByProductStat(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantitySold: json['quantitySold'] as int? ?? 0,
      totalRevenue: _parseDouble(json['totalRevenue']),
    );
  }

  /// Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'quantitySold': quantitySold,
      'totalRevenue': totalRevenue,
    };
  }

  @override
  String toString() =>
      'RevenueByProductStat(product: $productName, qty: $quantitySold, revenue: $totalRevenue)';
}

/// Parse double from various JSON formats
double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
