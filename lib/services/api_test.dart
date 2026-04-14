/// API Integration Test/Demo File
/// This file demonstrates how to use the API services
/// Run with: dart run lib/services/api_test.dart (when running locally)
/// Or use in main.dart of a test app for integration testing

import '../utils/logger.dart';
import 'index.dart';

/// Demo class for testing API services
class ApiIntegrationTest {
  final authService = AuthService();
  final productService = ProductService();
  final categoryService = CategoryService();
  final customerService = CustomerService();
  final orderService = OrderService();

  /// Run all API tests
  Future<void> runTests() async {
    AppLogger.info('Starting API Integration Tests...');
    AppLogger.debug('');

    // Test 1: Login
    await _testLogin();
    AppLogger.debug('');

    // Test 2: Get Categories
    await _testGetCategories();
    AppLogger.debug('');

    // Test 3: Get Products
    await _testGetProducts();
    AppLogger.debug('');

    // Test 4: Get Customers
    await _testGetCustomers();
    AppLogger.debug('');

    // Test 5: Get Orders
    await _testGetOrders();
    AppLogger.debug('');

    // Test 6: Get Statistics
    await _testGetStatistics();
    AppLogger.debug('');

    AppLogger.success('All API tests completed!');
  }

  /// Test Login
  Future<void> _testLogin() async {
    AppLogger.info('Test 1: Login');
    AppLogger.logRequest('POST', '/authentication/jwt/login');

    // TODO: Replace with actual test credentials
    // For now, just show the structure
    print('''
    Testing Login:
    - Phone: 0901234567
    - Password: ****
    
    Expected Response:
    {
      "isSuccess": true,
      "data": {
        "userId": "...",
        "tokenString": "eyJ...",
        "roleListCode": ["ADMIN"],
        "rights": ["PRODUCT.VIEW", "ORDER.ADD"]
      }
    }
    ''');

    AppLogger.warning('Login test - Requires valid credentials. Skipping actual call.');
  }

  /// Test Get Categories
  Future<void> _testGetCategories() async {
    AppLogger.info('Test 2: Get Categories');
    AppLogger.logRequest('GET', '/categories?page=1&size=10');

    try {
      final response = await categoryService.getCategories(page: 1, size: 10);

      if (response.isSuccess && response.data != null) {
        AppLogger.success('✅ Fetched ${response.data!.items.length} categories');
        for (final category in response.data!.items) {
          AppLogger.debug('   - ${category.name} (${category.id})');
        }
      } else {
        AppLogger.error('❌ Failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('❌ Exception: $e');
    }
  }

  /// Test Get Products
  Future<void> _testGetProducts() async {
    AppLogger.info('Test 3: Get Products');
    AppLogger.logRequest('GET', '/products?page=1&size=10');

    try {
      final response = await productService.getProducts(page: 1, size: 10);

      if (response.isSuccess && response.data != null) {
        AppLogger.success('✅ Fetched ${response.data!.items.length} products');
        for (final product in response.data!.items.take(3)) {
          AppLogger.debug(
              '   - ${product.name}: ${product.currentPrice}đ (Stock: ${product.stockQuantity})');
        }
        if (response.data!.items.length > 3) {
          AppLogger.debug('   ... and ${response.data!.items.length - 3} more products');
        }
      } else {
        AppLogger.error('❌ Failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('❌ Exception: $e');
    }
  }

  /// Test Get Customers
  Future<void> _testGetCustomers() async {
    AppLogger.info('Test 4: Get Customers');
    AppLogger.logRequest('GET', '/customers?page=1&size=10');

    try {
      final response = await customerService.getCustomers(page: 1, size: 10);

      if (response.isSuccess && response.data != null) {
        AppLogger.success('✅ Fetched ${response.data!.items.length} customers');
        for (final customer in response.data!.items.take(3)) {
          AppLogger.debug('   - ${customer.name} (${customer.phoneNumber})');
        }
        if (response.data!.items.length > 3) {
          AppLogger.debug('   ... and ${response.data!.items.length - 3} more customers');
        }
      } else {
        AppLogger.error('❌ Failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('❌ Exception: $e');
    }
  }

  /// Test Get Orders
  Future<void> _testGetOrders() async {
    AppLogger.info('Test 5: Get Orders');
    AppLogger.logRequest('GET', '/orders?page=1&size=10');

    try {
      final response = await orderService.getOrders(page: 1, size: 10);

      if (response.isSuccess && response.data != null) {
        AppLogger.success('✅ Fetched ${response.data!.items.length} orders');
        for (final order in response.data!.items.take(3)) {
          AppLogger.debug(
              '   - Order ${order.id}: ${order.totalAmount}đ (${order.itemCount} items)');
        }
        if (response.data!.items.length > 3) {
          AppLogger.debug('   ... and ${response.data!.items.length - 3} more orders');
        }
      } else {
        AppLogger.error('❌ Failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('❌ Exception: $e');
    }
  }

  /// Test Get Statistics
  Future<void> _testGetStatistics() async {
    AppLogger.info('Test 6: Get Statistics');

    // Test sold products
    AppLogger.logRequest('GET', '/orders/statistics/sold-products');
    try {
      final response = await orderService.getSoldProductsStatistics();

      if (response.isSuccess && response.data != null) {
        AppLogger.success('✅ Fetched ${response.data!.length} sold product stats');
        for (final stat in response.data!.take(3)) {
          AppLogger.debug(
              '   - ${stat.productName}: ${stat.quantitySold} units (${stat.totalRevenue}đ)');
        }
        if (response.data!.length > 3) {
          AppLogger.debug('   ... and ${response.data!.length - 3} more products');
        }
      } else {
        AppLogger.error('❌ Failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('❌ Exception: $e');
    }

    AppLogger.debug('');

    // Test revenue statistics
    AppLogger.logRequest('GET', '/orders/statistics/revenue-by-product');
    try {
      final response = await orderService.getRevenueStatistics();

      if (response.isSuccess && response.data != null) {
        AppLogger.success('✅ Fetched ${response.data!.length} revenue stats');
        for (final stat in response.data!.take(3)) {
          AppLogger.debug('   - ${stat.productName}: ${stat.totalRevenue}đ');
        }
        if (response.data!.length > 3) {
          AppLogger.debug('   ... and ${response.data!.length - 3} more products');
        }
      } else {
        AppLogger.error('❌ Failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('❌ Exception: $e');
    }
  }
}

/// Integration test flow example
class IntegrationTestFlow {
  /// Example: Complete order flow
  static Future<void> exampleOrderFlow() async {
    AppLogger.info('=== Example: Complete Order Flow ===');

    final productService = ProductService();
    final customerService = CustomerService();
    final orderService = OrderService();

    try {
      // Step 1: Login
      AppLogger.info('Step 1: Login');
      // Note: Login requires actual valid credentials
      // final loginResponse = await authService.login(
      //   phoneNumber: '0901234567',
      //   password: 'password123',
      // );

      // Step 2: Get products
      AppLogger.info('Step 2: Get available products');
      final productsResponse = await productService.getProducts(size: 5);
      if (!productsResponse.isSuccess) throw Exception('Failed to fetch products');

      // Step 3: Get customers
      AppLogger.info('Step 3: Get available customers');
      final customersResponse = await customerService.getCustomers(size: 5);
      if (!customersResponse.isSuccess) throw Exception('Failed to fetch customers');

      if (customersResponse.data?.items.isEmpty ?? true) {
        throw Exception('No customers available');
      }

      // Step 4: Create order
      AppLogger.info('Step 4: Create order');
      final customer = customersResponse.data!.items.first;
      final products = productsResponse.data!.items;

      if (products.isEmpty) throw Exception('No products available');

      final orderItems = products.take(2).map((product) {
        return {
          'orderId': '00000000-0000-0000-0000-000000000000',
          'productId': product.id,
        };
      }).toList();

      final createOrderResponse = await orderService.createOrder(
        customerId: customer.id,
        items: orderItems,
      );

      if (createOrderResponse.isSuccess) {
        AppLogger.success('✅ Order created successfully!');
        AppLogger.info('Order: ${createOrderResponse.data}');
      } else {
        AppLogger.error('Failed to create order: ${createOrderResponse.message}');
      }
    } catch (e) {
      AppLogger.error('Error in order flow: $e');
    }
  }
}
