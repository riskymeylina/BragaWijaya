class AdminPropertyModel {
  final int id;
  final String slug;
  final String title;
  final String category;
  final String location;
  final String? address;
  final double price;
  final String? thumbnailUrl;
  final String? imageUrl;
  final String? promoBadge;
  final String? shortDescription;
  final String? description;
  final int? bedrooms;
  final int? bathrooms;
  final int? buildingArea;
  final int? landArea;
  final String status;
  final bool isFeatured;

  const AdminPropertyModel({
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
  });

  factory AdminPropertyModel.fromJson(Map<String, dynamic> json) {
    return AdminPropertyModel(
      id: _toInt(json['id']) ?? 0,
      slug: _toText(json['slug']),
      title: _toText(json['title']),
      category: _toText(json['category']),
      location: _toText(json['location']),
      address: _toOptionalText(json['address']),
      price: _toDouble(json['price']),
      thumbnailUrl: _toOptionalText(json['thumbnailUrl']),
      imageUrl: _toOptionalText(json['imageUrl']),
      promoBadge: _toOptionalText(json['promoBadge']),
      shortDescription: _toOptionalText(json['shortDescription']),
      description: _toOptionalText(json['description']),
      bedrooms: _toInt(json['bedrooms']),
      bathrooms: _toInt(json['bathrooms']),
      buildingArea: _toInt(json['buildingArea']),
      landArea: _toInt(json['landArea']),
      status: _toText(json['status']).isEmpty
          ? 'available'
          : _toText(json['status']),
      isFeatured: json['isFeatured'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'title': title,
    'category': category,
    'location': location,
    'address': address,
    'price': price,
    'thumbnailUrl': thumbnailUrl,
    'imageUrl': imageUrl,
    'promoBadge': promoBadge,
    'shortDescription': shortDescription,
    'description': description,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'buildingArea': buildingArea,
    'landArea': landArea,
    'status': status,
    'isFeatured': isFeatured,
  };
}

class AdminUserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? createdAt;

  const AdminUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.createdAt,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: _toInt(json['id']) ?? 0,
      name: _toText(json['name']),
      email: _toText(json['email']),
      phone: _toOptionalText(json['phone']),
      role: _toText(json['role']),
      createdAt: _toOptionalText(json['createdAt']),
    );
  }
}

class AdminGlobalReportModel {
  final int totalProperties;
  final int availableProperties;
  final int bookingProperties;
  final int soldProperties;
  final int totalBuyers;
  final int totalStaff;
  final int totalTransactions;
  final int confirmedTransactions;
  final double totalRevenue;

  const AdminGlobalReportModel({
    required this.totalProperties,
    required this.availableProperties,
    required this.bookingProperties,
    required this.soldProperties,
    required this.totalBuyers,
    required this.totalStaff,
    required this.totalTransactions,
    required this.confirmedTransactions,
    required this.totalRevenue,
  });

  factory AdminGlobalReportModel.fromJson(Map<String, dynamic> json) {
    return AdminGlobalReportModel(
      totalProperties: _toInt(json['total_properties']) ?? 0,
      availableProperties: _toInt(json['available_properties']) ?? 0,
      bookingProperties: _toInt(json['booking_properties']) ?? 0,
      soldProperties: _toInt(json['sold_properties']) ?? 0,
      totalBuyers: _toInt(json['total_buyers']) ?? 0,
      totalStaff: _toInt(json['total_staff']) ?? 0,
      totalTransactions: _toInt(json['total_transactions']) ?? 0,
      confirmedTransactions: _toInt(json['confirmed_transactions']) ?? 0,
      totalRevenue: _toDouble(json['total_revenue']),
    );
  }
}

class AdminAvailabilitySummaryModel {
  final String status;
  final int total;

  const AdminAvailabilitySummaryModel({
    required this.status,
    required this.total,
  });

  factory AdminAvailabilitySummaryModel.fromJson(Map<String, dynamic> json) {
    return AdminAvailabilitySummaryModel(
      status: _toText(json['status']),
      total: _toInt(json['total']) ?? 0,
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim()) ?? 0;
}

String _toText(dynamic value) => value?.toString() ?? '';

String? _toOptionalText(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text.toLowerCase() == 'null') return null;
  return text;
}
