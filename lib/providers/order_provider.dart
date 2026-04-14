import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/index.dart';
import '../utils/logger.dart';

/// Order item in cart (Product + Quantity)
class OrderLineItem {
  final Product product;
  int quantity;

  OrderLineItem({
    required this.product,
    required this.quantity,
  });

  /// Calculate line total (price * quantity)
  double get lineTotal => product.currentPrice * quantity;

  /// Update quantity with validation (no negative)
  void updateQuantity(int newQuantity) {
    if (newQuantity >= 0) {
      quantity = newQuantity;
    }
  }

  /// Increase quantity by 1
  void increment() {
    quantity++;
  }

  /// Decrease quantity by 1 (if > 0)
  void decrement() {
    if (quantity > 0) {
      quantity--;
    }
  }
}

/// Order Provider - State management for order creation
class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();
  final CustomerService _customerService = CustomerService();
  
  // State
  List<OrderLineItem> _cartItems = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<OrderLineItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// Get total cartAmount
  double get cartTotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.lineTotal);
  }

  /// Get total items count
  int get cartItemCount {
    return _cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Add product to cart or increase quantity if already exists
  void addOrUpdateItem(Product product, int quantity) {
    if (quantity <= 0) {
      AppLogger.warning('Quantity must be > 0');
      return;
    }

    // Check if product already in cart
    final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex != -1) {
      // Update existing item
      _cartItems[existingIndex].quantity += quantity;
      AppLogger.info('Updated ${product.name} quantity to ${_cartItems[existingIndex].quantity}');
    } else {
      // Add new item
      _cartItems.add(OrderLineItem(product: product, quantity: quantity));
      AppLogger.info('Added ${product.name} to cart');
    }
    
    notifyListeners();
  }

  /// Remove product from cart
  void removeItem(String productId) {
    _cartItems.removeWhere((item) => item.product.id == productId);
    AppLogger.info('Removed product $productId from cart');
    notifyListeners();
  }

  /// Update item quantity
  void updateItemQuantity(String productId, int newQuantity) {
    if (newQuantity < 0) {
      AppLogger.warning('Quantity cannot be negative');
      return;
    }

    final itemIndex = _cartItems.indexWhere((item) => item.product.id == productId);
    if (itemIndex != -1) {
      if (newQuantity == 0) {
        // Remove if quantity becomes 0
        removeItem(productId);
      } else {
        _cartItems[itemIndex].quantity = newQuantity;
        AppLogger.info('Updated quantity for $productId to $newQuantity');
        notifyListeners();
      }
    }
  }

  /// Increment item quantity
  void incrementQuantity(String productId) {
    final itemIndex = _cartItems.indexWhere((item) => item.product.id == productId);
    if (itemIndex != -1) {
      _cartItems[itemIndex].increment();
      notifyListeners();
    }
  }

  /// Decrement item quantity
  void decrementQuantity(String productId) {
    final itemIndex = _cartItems.indexWhere((item) => item.product.id == productId);
    if (itemIndex != -1) {
      _cartItems[itemIndex].decrement();
      if (_cartItems[itemIndex].quantity == 0) {
        removeItem(productId);
      } else {
        notifyListeners();
      }
    }
  }

  /// Clear cart
  void clearCart() {
    _cartItems.clear();
    _error = null;
    AppLogger.info('Cart cleared');
    notifyListeners();
  }

  /// Submit order with customer creation
  Future<bool> submitOrderWithCustomer({
    required String customerName,
    required String phoneNumber,
  }) async {
    if (_cartItems.isEmpty) {
      _error = 'Cart is empty';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Step 1: Create customer
      AppLogger.info('Creating customer: $customerName');
      final customerResponse = await _customerService.createCustomer(
        name: customerName,
        phoneNumber: phoneNumber,
      );

      if (!customerResponse.isSuccess || customerResponse.data == null) {
        _error = customerResponse.message ?? 'Failed to create customer';
        AppLogger.error('Error creating customer: ${_error}');
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final customerId = customerResponse.data!.id;
      AppLogger.success('Customer created: $customerId');

      // Step 2: Create order with customer ID
      final orderItems = _cartItems
          .map((item) => {
                'productId': item.product.id,
                'productName': item.product.name,
                'price': item.product.currentPrice,
                'quantity': item.quantity,
              })
          .toList();

      AppLogger.info('Creating order for customer: $customerId');
      final orderResponse = await _orderService.createOrder(
        customerId: customerId,
        items: orderItems,
      );

      if (orderResponse.isSuccess) {
        AppLogger.success('Order created successfully: ${orderResponse.data?.id}');
        _cartItems.clear();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = orderResponse.message ?? 'Failed to create order';
        AppLogger.error('Error creating order: ${_error}');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('Exception during order creation: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Legacy method - kept for backwards compatibility
  @Deprecated('Use submitOrder(customerName, phoneNumber) instead')
  Future<bool> submitOrder(String customerId) async {
    if (_cartItems.isEmpty) {
      _error = 'Cart is empty';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Convert cart items to order item maps for API
      final orderItems = _cartItems
          .map((item) => {
                'productId': item.product.id,
                'productName': item.product.name,
                'price': item.product.currentPrice,
                'quantity': item.quantity,
              })
          .toList();

      // Call API
      final response = await _orderService.createOrder(
        customerId: customerId,
        items: orderItems,
      );

      if (response.isSuccess) {
        AppLogger.success('Order created successfully: ${response.data?.id}');
        _cartItems.clear(); // Clear cart after successful order
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message ?? 'Failed to create order';
        AppLogger.error('Error creating order: ${_error}');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error: $e';
      AppLogger.error('Exception creating order: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
