import '../config/app_config.dart';
import '../models/index.dart';
import 'dio_client.dart';

/// Category API Service
/// Handles category CRUD operations
class CategoryService {
  final DioClient _client = DioClient();

  /// Get category list with pagination
  Future<ApiResponse<PaginatedResponse<Category>>> getCategories({
    int page = 1,
    int size = AppConfig.defaultPageSize,
    String? sort = '-CreatedOnDate',
  }) async {
    final queryParams = {
      'page': page,
      'size': size,
      'sort': sort ?? '-CreatedOnDate',
    };

    try {
      final response = await _client.get<Map<String, dynamic>>(
        AppConfig.categoriesEndpoint,
        queryParameters: queryParams,
        fromJson: (json) => json as Map<String, dynamic>,
      );

      if (response.isSuccess && response.data != null) {
        final paginatedResponse = PaginatedResponse<Category>.fromJson(
          response.data!,
          (json) => Category.fromJson(json as Map<String, dynamic>),
        );
        return ApiResponse(
          isSuccess: true,
          message: response.message,
          data: paginatedResponse,
        );
      }

      return ApiResponse(
        isSuccess: false,
        message: response.message ?? 'Failed to fetch categories',
        data: null,
      );
    } catch (e) {
      return ApiResponse(
        isSuccess: false,
        message: 'Error fetching categories: $e',
        data: null,
      );
    }
  }

  /// Get single category by ID
  Future<ApiResponse<Category>> getCategoryById(String categoryId) async {
    return _client.get<Category>(
      '${AppConfig.categoriesEndpoint}/$categoryId',
      fromJson: (json) => Category.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Create new category
  Future<ApiResponse<Category>> createCategory({
    required String name,
    String? description,
  }) async {
    final data = {
      'name': name,
      'description': description,
    };

    return _client.post<Category>(
      AppConfig.categoriesEndpoint,
      data: data,
      fromJson: (json) => Category.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Update category
  Future<ApiResponse<Category>> updateCategory({
    required String categoryId,
    required String name,
    String? description,
  }) async {
    final data = {
      'name': name,
      'description': description,
    };

    return _client.put<Category>(
      '${AppConfig.categoriesEndpoint}/$categoryId',
      data: data,
      fromJson: (json) => Category.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Delete category
  Future<ApiResponse<void>> deleteCategory(String categoryId) async {
    return _client.delete<void>(
      '${AppConfig.categoriesEndpoint}/$categoryId',
    );
  }
}
