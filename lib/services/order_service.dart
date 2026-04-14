import 'dart:convert';

import '../config/app_config.dart';
import '../models/index.dart';
import 'dio_client.dart';

/// Order API Service
/// Handles order CRUD operations and statistics
class OrderService {
  final DioClient _client = DioClient();

  /// Get order list with pagination
  Future<ApiResponse<PaginatedResponse<Order>>> getOrders({
    int page = 1,
    int size = AppConfig.defaultPageSize,
    String? sort = '-CreatedOnDate',
    String? customerId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final queryParams = {
      'page': page,
      'size': size,
      'sort': sort ?? '-CreatedOnDate',
    };

    // Build filter
    final filter = <String, dynamic>{};
    if (customerId != null && customerId.isNotEmpty) {
      filter['customerId'] = customerId;
    }
    if (fromDate != null) {
      filter['fromDate'] = fromDate.toIso8601String();
    }
    if (toDate != null) {
      filter['toDate'] = toDate.toIso8601String();
    }

    if (filter.isNotEmpty) {
      queryParams['filter'] = jsonEncode(filter);
    }

    try {
      final response = await _client.get<Map<String, dynamic>>(
        AppConfig.ordersEndpoint,
        queryParameters: queryParams,
        fromJson: (json) => json as Map<String, dynamic>,
      );

      if (response.isSuccess && response.data != null) {
        final paginatedResponse = PaginatedResponse<Order>.fromJson(
          response.data!,
          (json) => Order.fromJson(json as Map<String, dynamic>),
        );
        return ApiResponse(
          isSuccess: true,
          message: response.message,
          data: paginatedResponse,
        );
      }

      return ApiResponse(
        isSuccess: false,
        message: response.message ?? 'Failed to fetch orders',
        data: null,
      );
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        message: 'Error fetching orders: $e',
        data: null,
      );
    }
  }

  /// Get single order by ID
  Future<ApiResponse<Order>> getOrderById(String orderId) async {
    return _client.get<Order>(
      '${AppConfig.ordersEndpoint}/$orderId',
      fromJson: (json) => Order.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Create new order
  Future<ApiResponse<Order>> createOrder({
    required String customerId,
    required List<Map<String, dynamic>> items,
  }) async {
    final data = {
      'customerId': customerId,
      'items': items,
    };

    return _client.post<Order>(
      AppConfig.ordersEndpoint,
      data: data,
      fromJson: (json) => Order.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Update order
  Future<ApiResponse<Order>> updateOrder({
    required String orderId,
    required String customerId,
    required List<Map<String, dynamic>> items,
  }) async {
    final data = {
      'customerId': customerId,
      'items': items,
    };

    return _client.put<Order>(
      '${AppConfig.ordersEndpoint}/$orderId',
      data: data,
      fromJson: (json) => Order.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Delete order
  Future<ApiResponse<void>> deleteOrder(String orderId) async {
    return _client.delete<void>(
      '${AppConfig.ordersEndpoint}/$orderId',
    );
  }

  /// Get statistics: sold products
  Future<ApiResponse<List<SoldProductStat>>> getSoldProductsStatistics({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final queryParams = <String, dynamic>{};

    // Build filter
    final filter = <String, dynamic>{};
    if (fromDate != null) {
      filter['fromDate'] = fromDate.toIso8601String();
    }
    if (toDate != null) {
      filter['toDate'] = toDate.toIso8601String();
    }

    if (filter.isNotEmpty) {
      queryParams['filter'] = jsonEncode(filter);
    }

    try {
      final response = await _client.get<dynamic>(
        '${AppConfig.ordersEndpoint}/statistics/sold-products',
        queryParameters: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        List<SoldProductStat> stats = [];
        
        // Handle both array and single object responses
        if (response.data is List) {
          // Array of products
          stats = (response.data as List)
              .map((item) =>
                  SoldProductStat.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (response.data is Map) {
          // Single product object
          stats = [
            SoldProductStat.fromJson(response.data as Map<String, dynamic>)
          ];
        }
        
        return ApiResponse(
          isSuccess: true,
          message: response.message,
          data: stats,
        );
      }

      return ApiResponse(
        isSuccess: false,
        message: response.message ?? 'Failed to fetch statistics',
        data: null,
      );
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        message: 'Error: $e',
        data: null,
      );
    }
  }

  /// Get statistics: revenue by product
  Future<ApiResponse<List<RevenueByProductStat>>> getRevenueStatistics({
    String? productName,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final queryParams = <String, dynamic>{};

    // Build filter
    final filter = <String, dynamic>{};
    if (productName != null && productName.isNotEmpty) {
      filter['productName'] = productName;
    }
    if (fromDate != null) {
      filter['fromDate'] = fromDate.toIso8601String();
    }
    if (toDate != null) {
      filter['toDate'] = toDate.toIso8601String();
    }

    if (filter.isNotEmpty) {
      queryParams['filter'] = jsonEncode(filter);
      print('🔍 Revenue API filter: $filter');
    }

    try {
      final response = await _client.get<dynamic>(
        '${AppConfig.ordersEndpoint}/statistics/revenue-by-product',
        queryParameters: queryParams,
      );

      print('📊 Revenue API response - data type: ${response.data.runtimeType}, data: ${response.data}');

      if (response.isSuccess && response.data != null) {
        List<RevenueByProductStat> stats = [];
        
        // Handle both array and single object responses
        if (response.data is List) {
          // Array of products
          stats = (response.data as List)
              .map((item) =>
                  RevenueByProductStat.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (response.data is Map) {
          // Single product object
          stats = [
            RevenueByProductStat.fromJson(response.data as Map<String, dynamic>)
          ];
        }
        
        return ApiResponse(
          isSuccess: true,
          message: response.message,
          data: stats,
        );
      }

      return ApiResponse(
        isSuccess: false,
        message: response.message ?? 'Failed to fetch statistics',
        data: null,
      );
    } catch (e) {
      print('❌ Revenue API error: $e');
      return ApiResponse(
        isSuccess: false,
        message: 'Error: $e',
        data: null,
      );
    }
  }
}
