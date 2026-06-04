class Product {
  final int id;
  final int typeId;
  final String name;
  final String unit;
  final String? typeName;
  final String? categoryName;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.typeId,
    required this.name,
    required this.unit,
    this.typeName,
    this.categoryName,
    this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle both string and int IDs
    int parsedId;
    if (json['id'] is String) {
      parsedId = int.tryParse(json['id']) ?? 0;
    } else {
      parsedId = json['id'] ?? 0;
    }

    int parsedTypeId;
    if (json['type_id'] is String) {
      parsedTypeId = int.tryParse(json['type_id']) ?? 0;
    } else {
      parsedTypeId = json['type_id'] ?? 0;
    }

    return Product(
      id: parsedId,
      typeId: parsedTypeId,
      name: json['name']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      typeName: json['type_name']?.toString(),
      categoryName: json['category_name']?.toString(),
      createdAt:
          json['created_at'] != null
              ? DateTime.tryParse(json['created_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type_id': typeId,
      'name': name,
      'unit': unit,
      'type_name': typeName,
      'category_name': categoryName,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Product{id: $id, typeId: $typeId, name: $name, unit: $unit, typeName: $typeName}';
  }
}
