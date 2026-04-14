/// Generic API Response wrapper
/// All API responses follow this structure: { isSuccess, message, data }
class ApiResponse<T> {
  final bool isSuccess;
  final String? message;
  final T? data;

  ApiResponse({
    required this.isSuccess,
    this.message,
    this.data,
  });

  /// Parse from JSON map
  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromJsonT) {
    return ApiResponse<T>(
      isSuccess: json['isSuccess'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null ? fromJsonT?.call(json['data']) : null,
    );
  }

  /// Check if response is successful
  bool get isSuccessful => isSuccess && data != null;

  /// Get error message or default
  String get errorMessage => message ?? 'An unknown error occurred';

  @override
  String toString() =>
      'ApiResponse(isSuccess: $isSuccess, message: $message, data: $data)';
}

/// Paginated API Response
class PaginatedResponse<T> {
  final List<T> items;
  final int totalCount;
  final int page;
  final int size;
  final int totalPages;

  PaginatedResponse({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.size,
    required this.totalPages,
  });

  /// Parse from JSON map
  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    // Handle both 'items' (custom format) and 'content' (standard API format)
    final contentArray = (json['items'] ?? json['content']) as List<dynamic>?;
    final itemsList = contentArray
            ?.map((item) => fromJsonT(item))
            .toList() ??
        [];

    // Handle both 'totalCount' (custom) and 'totalElements' (standard API)
    final totalCount = json['totalCount'] ?? json['totalElements'] as int? ?? 0;

    return PaginatedResponse<T>(
      items: itemsList,
      totalCount: totalCount as int,
      page: json['page'] as int? ?? 1,
      size: json['size'] as int? ?? 20,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  /// Check if has next page
  bool get hasNextPage => page < totalPages;

  /// Check if has previous page
  bool get hasPreviousPage => page > 1;

  /// Get next page number
  int get nextPage => page + 1;

  /// Get previous page number
  int get previousPage => page - 1;

  @override
  String toString() =>
      'PaginatedResponse(items: ${items.length}, totalCount: $totalCount, page: $page, totalPages: $totalPages)';
}

/// Custom Exception for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? responseBody;

  ApiException({
    required this.message,
    this.statusCode,
    this.responseBody,
  });

  @override
  String toString() {
    if (statusCode != null) {
      return 'ApiException($statusCode): $message';
    }
    return 'ApiException: $message';
  }
}
