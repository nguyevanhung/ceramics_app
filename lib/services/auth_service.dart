import '../config/app_config.dart';
import '../models/index.dart';
import 'dio_client.dart';

/// Authentication API Service
/// Handles login, logout, and token management
class AuthService {
  final DioClient _client = DioClient();

  /// Login with phone number and password
  Future<ApiResponse<LoginResponse>> login({
    required String phoneNumber,
    required String password,
    bool rememberMe = false,
    String? deviceToken,
  }) async {
    final request = LoginRequest(
      phoneNumber: phoneNumber,
      password: password,
      rememberMe: rememberMe,
      deviceToken: deviceToken,
    );

    final response = await _client.post<LoginResponse>(
      '${AppConfig.authenticationEndpoint}/jwt/login',
      data: request.toJson(),
      fromJson: (json) => LoginResponse.fromJson(json as Map<String, dynamic>),
    );

    // Save token if login successful
    if (response.isSuccess && response.data != null) {
      await _client.saveToken(response.data!.tokenString);
    }

    return response;
  }

  /// Logout and clear token
  Future<ApiResponse<void>> logout({bool isMobileDevice = true}) async {
    final response = await _client.post<void>(
      '${AppConfig.authenticationEndpoint}/logout',
      queryParameters: {'isMobileDevice': isMobileDevice.toString()},
    );

    // Clear token if logout successful
    if (response.isSuccess) {
      await _client.clearToken();
    }

    return response;
  }

  /// Get current token info
  Future<ApiResponse<LoginResponse>> getTokenInfo() async {
    return _client.post<LoginResponse>(
      '${AppConfig.authenticationEndpoint}/jwt/info',
      fromJson: (json) => LoginResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// Register new account
  Future<ApiResponse<User>> register({
    required String name,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    String? email,
    int? gender,
  }) async {
    final data = {
      'name': name,
      'phoneNumber': phoneNumber,
      'password': password,
      'confirmPassword': confirmPassword,
      'email': email,
      'gender': gender,
    };

    return _client.post<User>(
      '${AppConfig.authenticationEndpoint}/register',
      data: data,
      fromJson: (json) => User.fromJson(json as Map<String, dynamic>),
    );
  }
}
