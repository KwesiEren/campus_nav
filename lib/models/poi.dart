class PlaceOfInterest {
  final String id;
  final String name;
  final String? description;
  final int categoryId;
  final String categoryName;
  final List<String> imageUrls;
  final double latitude;
  final double longitude;

  PlaceOfInterest({
    required this.id,
    required this.name,
    this.description,
    required this.categoryId,
    required this.categoryName,
    required this.imageUrls,
    required this.latitude,
    required this.longitude,
  });

  factory PlaceOfInterest.fromJson(Map<String, dynamic> json) {
    final loc = json['location'];
    return PlaceOfInterest(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      categoryId: json['category_id'],
      categoryName: json['category_name'] ?? '',
      imageUrls: List<String>.from(json['images'] ?? []),
      latitude: loc['lat']?.toDouble() ?? 0.0,
      longitude: loc['lng']?.toDouble() ?? 0.0,
    );
  }
}
