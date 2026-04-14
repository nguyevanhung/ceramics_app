/// Customer Model
class Customer {
  final String id;
  final String name;
  final String phoneNumber;
  final String? email;
  final String? address;
  final DateTime? createdOnDate;
  final DateTime? updatedOnDate;

  Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.email,
    this.address,
    this.createdOnDate,
    this.updatedOnDate,
  });

  /// Convert JSON to Customer object
  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      email: json['email'] as String?,
      address: json['address'] as String?,
      createdOnDate: json['createdOnDate'] != null
          ? DateTime.tryParse(json['createdOnDate'] as String)
          : null,
      updatedOnDate: json['updatedOnDate'] != null
          ? DateTime.tryParse(json['updatedOnDate'] as String)
          : null,
    );
  }

  /// Convert Customer object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'address': address,
      'createdOnDate': createdOnDate?.toIso8601String(),
      'updatedOnDate': updatedOnDate?.toIso8601String(),
    };
  }

  /// Create copy with modifications
  Customer copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? address,
    DateTime? createdOnDate,
    DateTime? updatedOnDate,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      createdOnDate: createdOnDate ?? this.createdOnDate,
      updatedOnDate: updatedOnDate ?? this.updatedOnDate,
    );
  }

  @override
  String toString() => 'Customer(id: $id, name: $name, phone: $phoneNumber)';
}
