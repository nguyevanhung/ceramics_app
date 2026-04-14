/// Simple Logger Utility for debugging and logging
class AppLogger {
  static const String _prefix = '[CeramicsApp]';

  /// Log info message
  static void info(String message) {
    print('$_prefix ℹ️  $message');
  }

  /// Log success message
  static void success(String message) {
    print('$_prefix ✅ $message');
  }

  /// Log warning message
  static void warning(String message) {
    print('$_prefix ⚠️  $message');
  }

  /// Log error message
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    print('$_prefix ❌ $message');
    if (error != null) print('   Error: $error');
    if (stackTrace != null) print('   StackTrace: $stackTrace');
  }

  /// Log debug message
  static void debug(String message) {
    print('$_prefix 🐛 $message');
  }

  /// Log API request
  static void logRequest(String method, String endpoint, {dynamic data}) {
    print('$_prefix 📤 $method $endpoint');
    if (data != null) {
      print('   Body: $data');
    }
  }

  /// Log API response
  static void logResponse(String endpoint, {required int statusCode, dynamic data}) {
    print('$_prefix 📥 Response: $endpoint [$statusCode]');
    if (data != null) {
      print('   Data: $data');
    }
  }
}
