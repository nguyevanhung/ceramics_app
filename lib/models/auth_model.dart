/// Login Request Model
class LoginRequest {
  final String phoneNumber;
  final String password;
  final bool rememberMe;
  final String? deviceToken;

  LoginRequest({
    required this.phoneNumber,
    required this.password,
    this.rememberMe = false,
    this.deviceToken,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'password': password,
      'rememberMe': rememberMe,
      'deviceToken': deviceToken,
    };
  }
}

/// Login Response Model
class LoginResponse {
  final String userId;
  final String tokenString;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final List<String> roleListCode;
  final List<String> rights;

  LoginResponse({
    required this.userId,
    required this.tokenString,
    required this.issuedAt,
    required this.expiresAt,
    required this.roleListCode,
    required this.rights,
  });

  /// Convert JSON to LoginResponse object
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      userId: json['userId'] as String? ?? '',
      tokenString: json['tokenString'] as String? ?? '',
      issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ?? DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ?? DateTime.now(),
      roleListCode: List<String>.from(json['roleListCode'] as List<dynamic>? ?? []),
      rights: List<String>.from(json['rights'] as List<dynamic>? ?? []),
    );
  }

  /// Check if token is expired
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Check if token is still valid
  bool get isValid => !isExpired;

  @override
  String toString() => 'LoginResponse(userId: $userId, roles: $roleListCode)';
}

/// User Model
class User {
  final String id;
  final String name;
  final String phoneNumber;
  final String? email;
  final int? gender; // 0=Unknown, 1=Male, 2=Female
  final bool isActive;
  final List<String> roleListCode;

  User({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.email,
    this.gender,
    this.isActive = true,
    this.roleListCode = const [],
  });

  /// Convert JSON to User object
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      email: json['email'] as String?,
      gender: json['gender'] as int?,
      isActive: json['isActive'] as bool? ?? true,
      roleListCode: List<String>.from(json['roleListCode'] as List<dynamic>? ?? []),
    );
  }

  /// Convert object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'gender': gender,
      'isActive': isActive,
      'roleListCode': roleListCode,
    };
  }

  @override
  String toString() => 'User(id: $id, name: $name, phone: $phoneNumber)';
}
