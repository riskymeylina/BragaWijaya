class PropertyModel {
  final int id;
  final String slug;
  final String title;
  final String category;
  final String location;
  final String address;
  final int price;
  final String thumbnailUrl;
  final String imageUrl;
  final String? promoBadge;
  final String shortDescription;
  final String description;
  final int? bedrooms;
  final int? bathrooms;
  final int? buildingArea;
  final int? landArea;
  final String status;
  final bool isFeatured;
  final List<PropertyGalleryItem> gallery;

  const PropertyModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.category,
    required this.location,
    required this.address,
    required this.price,
    required this.thumbnailUrl,
    required this.imageUrl,
    required this.promoBadge,
    required this.shortDescription,
    required this.description,
    required this.bedrooms,
    required this.bathrooms,
    required this.buildingArea,
    required this.landArea,
    required this.status,
    required this.isFeatured,
    required this.gallery,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: (json['id'] as num).toInt(),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      price: (json['price'] as num).toInt(),
      thumbnailUrl: (json['thumbnailUrl'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      promoBadge: json['promoBadge']?.toString(),
      shortDescription: (json['shortDescription'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      bedrooms: _toNullableInt(json['bedrooms']),
      bathrooms: _toNullableInt(json['bathrooms']),
      buildingArea: _toNullableInt(json['buildingArea']),
      landArea: _toNullableInt(json['landArea']),
      status: (json['status'] ?? '').toString(),
      isFeatured: json['isFeatured'] == true,
      gallery: _parseGallery(json['gallery']),
    );
  }

  static List<PropertyGalleryItem> _parseGallery(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map>()
        .map((item) => PropertyGalleryItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static int? _toNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    return (value as num).toInt();
  }
}

class PropertyGalleryItem {
  final int id;
  final String imageUrl;
  final String title;
  final String subtitle;
  final List<String> details;

  const PropertyGalleryItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.details,
  });

  factory PropertyGalleryItem.fromJson(Map<String, dynamic> json) {
    return PropertyGalleryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      details: _parseDetails(json['details']),
    );
  }

  static List<String> _parseDetails(dynamic value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }
}
