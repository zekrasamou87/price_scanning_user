class Section {
  final int id;
  final int cityId;
  final String name;
  final String? createdAt;
  final String? cityName;

  Section({
    required this.id,
    required this.cityId,
    required this.name,
    this.createdAt,
    this.cityName,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: int.parse(json['id'].toString()),
      cityId: int.parse(json['city_id'].toString()),
      name: json['name'],
      createdAt: json['created_at'],
      cityName: json['city_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'city_id': cityId, 'name': name};
  }
}
