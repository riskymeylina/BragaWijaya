class ConsultationRequestModel {
  final int id;
  final int buyerUserId;
  final String buyerName;
  final int? propertyId;
  final String? propertyTitle;
  final String? propertyLocation;
  final String topic;
  final String preferredContactMethod;
  final String message;
  final String status;
  final String? staffNotes;
  final int? processedByUserId;
  final String? processedByName;
  final String? processedAt;
  final String? createdAt;
  final String? updatedAt;

  const ConsultationRequestModel({
    required this.id,
    required this.buyerUserId,
    required this.buyerName,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyLocation,
    required this.topic,
    required this.preferredContactMethod,
    required this.message,
    required this.status,
    required this.staffNotes,
    required this.processedByUserId,
    required this.processedByName,
    required this.processedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConsultationRequestModel.fromJson(Map<String, dynamic> json) {
    final id = _toInt(json['id']);
    final buyerUserId = _toInt(json['buyerUserId']);

    if (id == null || buyerUserId == null) {
      throw const FormatException('Data konsultasi tidak valid');
    }

    return ConsultationRequestModel(
      id: id,
      buyerUserId: buyerUserId,
      buyerName: _toText(json['buyerName']),
      propertyId: _toInt(json['propertyId']),
      propertyTitle: _toOptionalText(json['propertyTitle']),
      propertyLocation: _toOptionalText(json['propertyLocation']),
      topic: _toText(json['topic']),
      preferredContactMethod: _toText(json['preferredContactMethod']),
      message: _toText(json['message']),
      status: _toText(json['status']),
      staffNotes: _toOptionalText(json['staffNotes']),
      processedByUserId: _toInt(json['processedByUserId']),
      processedByName: _toOptionalText(json['processedByName']),
      processedAt: _toOptionalText(json['processedAt']),
      createdAt: _toOptionalText(json['createdAt']),
      updatedAt: _toOptionalText(json['updatedAt']),
    );
  }

  bool get isPending => status == 'pending';
  bool get isContacted => status == 'contacted';
  bool get isResolved => status == 'resolved';
  bool get isRejected => status == 'rejected';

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
    if (text == null || text.isEmpty || text.toLowerCase() == 'null') {
      return null;
    }
    return text;
  }
}
