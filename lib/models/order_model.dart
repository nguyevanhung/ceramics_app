import 'customer_model.dart';

/// Order Item Model (line item in order)
class OrderItem {
  final String id;
  final String orderId;
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double totalPrice;
  final String? imageUrl; // For UI display
  final DateTime? createdOnDate;

  OrderItem({
    this.id = '',
    this.orderId = '',
    required this.productId,
    required this.productName,
    this.unitPrice = 0,
    required this.quantity,
    this.totalPrice = 0,
    this.imageUrl,
    this.createdOnDate,
  });

  // Constructor for creating new order items (with price)
  OrderItem.create({
    required this.productId,
    required this.productName,
    required double price,
    required this.quantity,
    this.imageUrl,
  })  : id = '',
        orderId = '',
        unitPrice = price,
        totalPrice = price * quantity,
        createdOnDate = null;

  /// Convert JSON to OrderItem object
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String? ?? '',
      orderId: json['orderId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      unitPrice: _parseDouble(json['unitPrice']),
      quantity: json['quantity'] as int? ?? 0,
      totalPrice: _parseDouble(json['totalPrice']),
      imageUrl: json['imageUrl'] as String?,
      createdOnDate: json['createdOnDate'] != null
          ? DateTime.tryParse(json['createdOnDate'] as String)
          : null,
    );
  }

  /// Convert OrderItem object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'productId': productId,
      'productName': productName,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'imageUrl': imageUrl,
      'createdOnDate': createdOnDate?.toIso8601String(),
    };
  }

  @override
  String toString() =>
      'OrderItem(productName: $productName, qty: $quantity, total: $totalPrice)';
}

/// Order Model
class Order {
  final String id;
  final String customerId;
  final Customer? customer;
  final List<OrderItem> items;
  final double totalAmount;
  final int itemCount;
  final DateTime? orderDate;
  final DateTime? createdOnDate;
  final DateTime? updatedOnDate;

  Order({
    required this.id,
    required this.customerId,
    this.customer,
    required this.items,
    required this.totalAmount,
    required this.itemCount,
    this.orderDate,
    this.createdOnDate,
    this.updatedOnDate,
  });

  /// Convert JSON to Order object
  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];
    final items = itemsJson
        .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
        .toList();

    final customerJson = json['customer'] as Map<String, dynamic>?;
    final customer =
        customerJson != null ? Customer.fromJson(customerJson) : null;

    return Order(
      id: json['id'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      customer: customer,
      items: items,
      totalAmount: _parseDouble(json['totalAmount']),
      itemCount: json['itemCount'] as int? ?? 0,
      orderDate: json['orderDate'] != null
          ? DateTime.tryParse(json['orderDate'] as String)
          : null,
      createdOnDate: json['createdOnDate'] != null
          ? DateTime.tryParse(json['createdOnDate'] as String)
          : null,
      updatedOnDate: json['updatedOnDate'] != null
          ? DateTime.tryParse(json['updatedOnDate'] as String)
          : null,
    );
  }

  /// Convert Order object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customer': customer?.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'itemCount': itemCount,
      'orderDate': orderDate?.toIso8601String(),
      'createdOnDate': createdOnDate?.toIso8601String(),
      'updatedOnDate': updatedOnDate?.toIso8601String(),
    };
  }

  /// Create copy with modifications
  Order copyWith({
    String? id,
    String? customerId,
    Customer? customer,
    List<OrderItem>? items,
    double? totalAmount,
    int? itemCount,
    DateTime? orderDate,
    DateTime? createdOnDate,
    DateTime? updatedOnDate,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customer: customer ?? this.customer,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      itemCount: itemCount ?? this.itemCount,
      orderDate: orderDate ?? this.orderDate,
      createdOnDate: createdOnDate ?? this.createdOnDate,
      updatedOnDate: updatedOnDate ?? this.updatedOnDate,
    );
  }

  @override
  String toString() =>
      'Order(id: $id, customerId: $customerId, totalAmount: $totalAmount)';
}

/// Parse double from various JSON formats
double _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Request model for creating new order
class CreateOrderRequest {
  final String customerId;
  final List<OrderItem> items;

  CreateOrderRequest({
    required this.customerId,
    required this.items,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'items': items.map((item) => {
        'productId': item.productId,
        'productName': item.productName,
        'price': item.unitPrice,
        'quantity': item.quantity,
      }).toList(),
    };
  }

  @override
  String toString() => 'CreateOrderRequest(customerId: $customerId, items: ${items.length})';
}
