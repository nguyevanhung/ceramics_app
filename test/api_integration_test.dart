import 'package:dio/dio.dart';

/// API Integration Test - Test cácendpoint thực tế
void main() async {
  print('=== API Integration Test ===\n');

  final dio = Dio(BaseOptions(
    baseUrl: 'http://interview.geneat.pro/api/v1',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  String? token;

  try {
    // 1. LOG IN - Lấy JWT token
    print('📝 Step 1: Login...');
    final loginRes = await dio.post(
      '/authentication/jwt/login',
      data: {
        'phoneNumber': '0901234567',
        'password': '123456',
      },
    );

    token = loginRes.data['data']['tokenString'];
    print('✅ Login success!');
    print('Token: ${token?.substring(0, 50)}...\n');

    // 2. GET CATEGORIES
    print('📋 Step 2: Fetch categories...');
    final catRes = await dio.get(
      '/categories',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
      queryParameters: {'page': 1, 'size': 10},
    );

    final categories = catRes.data['data']['items'] ?? [];
    print('✅ Categories fetched! (${categories.length} items)');
    for (var cat in categories) {
      print('  - ${cat['id']}: ${cat['name']}');
    }

    // Lưu category ID đầu tiên để dùng après
    String? categoryId;
    if (categories.isNotEmpty) {
      categoryId = categories.first['id'];
      print('\n📌 Using categoryId: $categoryId\n');
    } else {
      print('⚠️  No categories found! Creating new one...\n');

      // Tạo danh mục mới nếu không có
      final createCatRes = await dio.post(
        '/categories',
        data: {'name': 'Test Category', 'description': 'For testing'},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      categoryId = createCatRes.data['data']['id'];
      print('✅ Created new category: $categoryId\n');
    }

    // 3. CREATE PRODUCT
    print('🛍️  Step 3: Create product...');
    final prodRes = await dio.post(
      '/products',
      data: {
        'name': 'Test Product ${DateTime.now().millisecondsSinceEpoch}',
        'categoryId': categoryId,
        'currentPrice': 150000,
        'stockQuantity': 50,
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final productId = prodRes.data['data']['id'];
    print('✅ Product created: $productId\n');

    // 4. CREATE CUSTOMER
    print('👤 Step 4: Create customer...');
    final custRes = await dio.post(
      '/customers',
      data: {
        'name': 'Test Customer',
        'phoneNumber': '0987654321',
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final customerId = custRes.data['data']['id'];
    print('✅ Customer created: $customerId\n');

    // 5. CREATE ORDER
    print('📦 Step 5: Create order...');
    final orderRes = await dio.post(
      '/orders',
      data: {
        'customerId': customerId,
        'items': [
          {
            'orderId': '00000000-0000-0000-0000-000000000000',
            'productId': productId,
          }
        ],
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final orderId = orderRes.data['data']['id'];
    final totalAmount = orderRes.data['data']['totalAmount'];
    print('✅ Order created: $orderId');
    print('   Total: $totalAmount đ\n');

    // 6. GET STATISTICS
    print('📊 Step 6: Get statistics...');
    final statsRes = await dio.get(
      '/orders/statistics/sold-products',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final stats = statsRes.data['data'] ?? [];
    print('✅ Statistics: ${stats.length} products sold');
    for (var stat in stats) {
      print('  - ${stat['productName']}: ${stat['quantitySold']} units, ${stat['totalRevenue']}đ');
    }

    print('\n✅✅✅ All tests passed! API is working correctly! ✅✅✅\n');
  } on DioException catch (e) {
    print('\n❌ API Error:');
    print('Status: ${e.response?.statusCode}');
    print('Message: ${e.message}');
    print('Response: ${e.response?.data}');
  } catch (e) {
    print('\n❌ Error: $e');
  }
}
