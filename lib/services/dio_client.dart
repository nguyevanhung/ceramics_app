import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import '../models/response_model.dart';

/// Dio HTTP Client with JWT support and error handling
class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio _dio;
  late FlutterSecureStorage _secureStorage;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    _secureStorage = const FlutterSecureStorage();
    _initializeDio();
  }

  /// Initialize Dio with configuration and interceptors
  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.fullApiUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ));

    // Add Interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );
  }

  /// Request interceptor: Add JWT token to headers
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _getStoredToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      print('Error adding token to request: $e');
    }
    handler.next(options);
  }

  /// Response interceptor
  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    handler.next(response);
  }

  /// Error interceptor with custom error handling
  void _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    print('❌ API Error: ${err.message}');
    print('   Status Code: ${err.response?.statusCode}');
    print('   Response: ${err.response?.data}');

    handler.next(err);
  }

  /// Get stored JWT token
  Future<String?> _getStoredToken() async {
    try {
      return await _secureStorage.read(key: 'jwt_token');
    } catch (e) {
      print('Error reading token from storage: $e');
      return null;
    }
  }

  /// Save JWT token to secure storage
  Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: 'jwt_token', value: token);
      print('✅ Token saved securely');
    } catch (e) {
      print('❌ Error saving token: $e');
    }
  }

  /// Clear JWT token from storage
  Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: 'jwt_token');
      print('✅ Token cleared');
    } catch (e) {
      print('❌ Error clearing token: $e');
    }
  }

  /// Generic GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
      );
      return _handleResponse(response, fromJson);
    } catch (e) {
      if (e is DioException) {
        return _handleDioError(e);
      }
      return ApiResponse<T>(
        isSuccess: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  /// Generic POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return _handleResponse(response, fromJson);
    } catch (e) {
      if (e is DioException) {
        return _handleDioError(e);
      }
      return ApiResponse<T>(
        isSuccess: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  /// Generic PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return _handleResponse(response, fromJson);
    } catch (e) {
      if (e is DioException) {
        return _handleDioError(e);
      }
      return ApiResponse<T>(
        isSuccess: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  /// Generic DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
      );
      return _handleResponse(response, fromJson);
    } catch (e) {
      if (e is DioException) {
        return _handleDioError(e);
      }
      return ApiResponse<T>(
        isSuccess: false,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }

  /// Handle successful response
  ApiResponse<T> _handleResponse<T>(
    Response response,
    T Function(dynamic)? fromJson,
  ) {
    try {
      final json = response.data as Map<String, dynamic>;
      
      // Extract the actual data from the API response wrapper
      final actualData = json['data'];
      
      // If no parser provided, keep raw data for service layer to handle
      final parsedData = fromJson != null && actualData != null 
          ? fromJson(actualData) 
          : actualData;
      
      // Reconstruct the response in ApiResponse format
      final wrappedResponse = {
        'data': parsedData,
        'isSuccess': json['isSuccess'] ?? true,
        'message': json['message'] ?? 'Success',
      };
      
      // Create ApiResponse directly since we've already handled fromJson
      return ApiResponse<T>(
        isSuccess: json['isSuccess'] ?? true,
        message: json['message'] as String?,
        data: parsedData as T?,
      );
    } catch (e) {
      return ApiResponse<T>(
        isSuccess: false,
        message: 'Error parsing response: $e',
        data: null,
      );
    }
  }

  /// Handle Dio errors
  ApiResponse<T> _handleDioError<T>(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    String errorMessage = 'An error occurred';

    // Parse error message from response if available
    if (responseData is Map<String, dynamic>) {
      errorMessage = responseData['message'] ?? errorMessage;
    }

    // Map status codes to user-friendly messages
    switch (statusCode) {
      case 400:
        errorMessage = 'Invalid request: ${errorMessage}';
        break;
      case 401:
        errorMessage = 'Unauthorized. Please login again.';
        break;
      case 403:
        errorMessage = 'You do not have permission to perform this action.';
        break;
      case 404:
        errorMessage = 'Resource not found.';
        break;
      case 500:
        errorMessage = 'Server error. Please try again later.';
        break;
      default:
        if (error.type == DioExceptionType.connectionTimeout) {
          errorMessage = 'Connection timeout. Please check your internet.';
        } else if (error.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Receive timeout. Please try again.';
        } else if (error.type == DioExceptionType.sendTimeout) {
          errorMessage = 'Send timeout. Please try again.';
        }
    }

    return ApiResponse<T>(
      isSuccess: false,
      message: errorMessage,
      data: null,
    );
  }

  /// Get Dio instance (for advanced use cases)
  Dio get dio => _dio;
}
