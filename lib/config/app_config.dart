/// Application Configuration
/// Contains API and app-level settings
class AppConfig {
  // API Configuration
  static const String apiBaseUrl = 'http://interview.geneat.pro';
  static const String apiVersion = 'v1';
  
  // Full API Base Path
  static String get fullApiUrl => '$apiBaseUrl/api/$apiVersion';
  
  // API Endpoints
  static const String authenticationEndpoint = '/authentication';
  static const String categoriesEndpoint = '/categories';
  static const String productsEndpoint = '/products';
  static const String customersEndpoint = '/customers';
  static const String ordersEndpoint = '/orders';
  static const String orderItemsEndpoint = '/order-items';
  static const String priceHistoriesEndpoint = '/product-price-histories';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // App Settings
  static const String appName = 'Ceramics App';
  static const String appVersion = '1.0.0';
  
  // UI Settings
  static const int defaultPageSize = 20;
  static const Duration defaultDebounceTime = Duration(milliseconds: 500);
}
