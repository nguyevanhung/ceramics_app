import '../config/app_config.dart';
import '../models/index.dart';
import 'dio_client.dart';

/// Customer API Service
/// Handles customer CRUD operations
class CustomerService {
  final DioClient _client = DioClient();

  /// Get customer list with pagination
  Future<ApiResponse<PaginatedResponse<Customer>>> getCustomers({
    int page = 1,
    int size = AppConfig.defaultPageSize,
    String? sort = '-CreatedOnDate',
  }) async {
    final queryParams = {
      'page': page,
      'size': size,
      'sort': sort ?? '-CreatedOnDate',
    };

    final response = await _client.get<Map<String, dynamic>>(
      AppConfig.customersEndpoint,
      queryParameters: queryParams,
    );

    if (response.isSuccess && response.data != null) {
      final paginatedResponse = PaginatedResponse<Customer>.fromJson(
        response.data!,
        (json) => Customer.fromJson(json as Map<String, dynamic>),
      );
      return ApiResponse(
        isSuccess: true,
        message: response.message,
        data: paginatedResponse,
      );
    }

    return ApiResponse(
      isSuccess: false,
      message: response.message ?? 'Failed to fetch customers',
      data: null,
    );
  }

  /// Get single customer by ID
  Future<ApiResponse<Customer>> getCustomerById(String customerId) async {
    return _client.get<Customer>(
      '${AppConfig.customersEndpoint}/$customerId',
      fromJson: (json) => Customer.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Create new customer
  Future<ApiResponse<Customer>> createCustomer({
    required String name,
    required String phoneNumber,
    String? email,
    String? address,
  }) async {
    final data = {
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'address': address,
    };

    return _client.post<Customer>(
      AppConfig.customersEndpoint,
      data: data,
      fromJson: (json) => Customer.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Update customer
  Future<ApiResponse<Customer>> updateCustomer({
    required String customerId,
    required String name,
    required String phoneNumber,
    String? email,
    String? address,
  }) async {
    final data = {
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'address': address,
    };

    return _client.put<Customer>(
      '${AppConfig.customersEndpoint}/$customerId',
      data: data,
      fromJson: (json) => Customer.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Delete customer
  Future<ApiResponse<void>> deleteCustomer(String customerId) async {
    return _client.delete<void>(
      '${AppConfig.customersEndpoint}/$customerId',
    );
  }
}
