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
  final String statusLabel;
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
    required this.statusLabel,
    required this.isFeatured,
    required this.gallery,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    final id = _toInt(json['id']);
    final price = _toInt(json['price']);

    if (id == null || price == null) {
      throw const FormatException('Data properti tidak valid');
    }

    return PropertyModel(
      id: id,
      slug: _toText(json['slug']),
      title: _toText(json['title']),
      category: _toText(json['category']),
      location: _toText(json['location']),
      address: _toText(json['address']),
      price: price,
      thumbnailUrl: _toText(json['thumbnailUrl']),
      imageUrl: _toText(json['imageUrl']),
      promoBadge: _toOptionalText(json['promoBadge']),
      shortDescription: _toText(json['shortDescription']),
      description: _toText(json['description']),
      bedrooms: _toInt(json['bedrooms']),
      bathrooms: _toInt(json['bathrooms']),
      buildingArea: _toInt(json['buildingArea']),
      landArea: _toInt(json['landArea']),
      status: _toText(json['status']),
      statusLabel:
          _toOptionalText(json['statusLabel']) ??
          _defaultStatusLabel(_toText(json['status'])),
      isFeatured: _toBool(json['isFeatured']),
      gallery: _parseGallery(json['gallery']),
    );
  }

  static String _defaultStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'booking':
        return 'Sedang Dibooking';
      case 'sold':
        return 'Terjual';
      case 'archived':
        return 'Diarsipkan';
      default:
        return 'Tersedia';
    }
  }

  static List<PropertyGalleryItem> _parseGallery(dynamic value) {
    if (value is! List) {
      return const [];
    }

    final items = <PropertyGalleryItem>[];
    for (final item in value.whereType<Map>()) {
      try {
        items.add(
          PropertyGalleryItem.fromJson(Map<String, dynamic>.from(item)),
        );
      } on FormatException {
        continue;
      }
    }
    return items;
  }

  static int? _toInt(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toInt();
    }

    if (value is String) {
      final normalized = value.trim();
      if (normalized.isEmpty) {
        return null;
      }
      return int.tryParse(normalized);
    }

    return null;
  }

  static String _toText(dynamic value) => value?.toString() ?? '';

  static String? _toOptionalText(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) {
      return null;
    }
    return text;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    final normalized = value?.toString().trim().toLowerCase();
    return normalized == 'true' || normalized == '1';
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
