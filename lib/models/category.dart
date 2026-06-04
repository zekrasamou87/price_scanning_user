class Category {
  final int id;
  final String name;
  final String? createdAt;

  Category({required this.id, required this.name, this.createdAt});

  factory Category.fromJson(Map<String, dynamic> json) {
    // Handle both string and int IDs
    int parsedId;
    if (json['id'] is String) {
      parsedId = int.tryParse(json['id']) ?? 0;
    } else {
      parsedId = json['id'] ?? 0;
    }

    return Category(
      id: parsedId,
      name: json['name']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'created_at': createdAt};
  }

  @override
  String toString() {
    return 'Category{id: $id, name: $name, createdAt: $createdAt}';
  }
}
