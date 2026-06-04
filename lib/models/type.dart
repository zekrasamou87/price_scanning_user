class MyType {
  final int id;
  final int categoryId;
  final String name;
  final String? categoryName;
  final DateTime? createdAt;

  MyType({
    required this.id,
    required this.categoryId,
    required this.name,
    this.categoryName,
    this.createdAt,
  });

  factory MyType.fromJson(Map<String, dynamic> json) {
    return MyType(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      categoryName: json['category_name'],
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'category_name': categoryName,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
