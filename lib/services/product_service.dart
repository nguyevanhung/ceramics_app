import 'dart:convert';

import '../config/app_config.dart';
import '../models/index.dart';
import 'dio_client.dart';

/// Product API Service
/// Handles product CRUD operations and fetching
class ProductService {
  final DioClient _client = DioClient();

  /// Get product list with pagination
  Future<ApiResponse<PaginatedResponse<Product>>> getProducts({
    int page = 1,
    int size = AppConfig.defaultPageSize,
    String? sort = '-CreatedOnDate',
    String? categoryId,
  }) async {
    final queryParams = {
      'page': page,
      'size': size,
      'sort': sort ?? '-CreatedOnDate',
    };

    // Add filter if categoryId provided
    if (categoryId != null && categoryId.isNotEmpty) {
      final filter = {'categoryId': categoryId};
      queryParams['filter'] = jsonEncode(filter);
    }

    try {
      final response = await _client.get<Map<String, dynamic>>(
        AppConfig.productsEndpoint,
        queryParameters: queryParams,
        fromJson: (json) => json as Map<String, dynamic>,
      );

      if (response.isSuccess && response.data != null) {
        final paginatedResponse = PaginatedResponse<Product>.fromJson(
          response.data!,
          (json) => Product.fromJson(json as Map<String, dynamic>),
        );
        return ApiResponse(
          isSuccess: true,
          message: response.message,
          data: paginatedResponse,
        );
      }

      return ApiResponse(
        isSuccess: false,
        message: response.message ?? 'Failed to fetch products',
        data: null,
      );
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        message: 'Error fetching products: $e',
        data: null,
      );
    }
  }

  /// Get single product by ID
  Future<ApiResponse<Product>> getProductById(String productId) async {
    return _client.get<Product>(
      '${AppConfig.productsEndpoint}/$productId',
      fromJson: (json) => Product.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Create new product
  Future<ApiResponse<Product>> createProduct({
    required String name,
    required String categoryId,
    required double currentPrice,
    required int stockQuantity,
  }) async {
    final data = {
      'name': name,
      'categoryId': categoryId,
      'currentPrice': currentPrice,
      'stockQuantity': stockQuantity,
    };

    return _client.post<Product>(
      AppConfig.productsEndpoint,
      data: data,
      fromJson: (json) => Product.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Update product
  Future<ApiResponse<Product>> updateProduct({
    required String productId,
    required String name,
    required String categoryId,
    required double currentPrice,
    required int stockQuantity,
  }) async {
    final data = {
      'name': name,
      'categoryId': categoryId,
      'currentPrice': currentPrice,
      'stockQuantity': stockQuantity,
    };

    return _client.put<Product>(
      '${AppConfig.productsEndpoint}/$productId',
      data: data,
      fromJson: (json) => Product.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Delete product
  Future<ApiResponse<void>> deleteProduct(String productId) async {
    return _client.delete<void>(
      '${AppConfig.productsEndpoint}/$productId',
    );
  }
}
