/// Category Model
class Category {
  final String id;
  final String name;
  final String? description;
  final DateTime? createdOnDate;
  final DateTime? updatedOnDate;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.createdOnDate,
    this.updatedOnDate,
  });

  /// Convert JSON to Category object
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      createdOnDate: json['createdOnDate'] != null
          ? DateTime.tryParse(json['createdOnDate'] as String)
          : null,
      updatedOnDate: json['updatedOnDate'] != null
          ? DateTime.tryParse(json['updatedOnDate'] as String)
          : null,
    );
  }

  /// Convert Category object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdOnDate': createdOnDate?.toIso8601String(),
      'updatedOnDate': updatedOnDate?.toIso8601String(),
    };
  }

  /// Create copy with modifications
  Category copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? createdOnDate,
    DateTime? updatedOnDate,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdOnDate: createdOnDate ?? this.createdOnDate,
      updatedOnDate: updatedOnDate ?? this.updatedOnDate,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
