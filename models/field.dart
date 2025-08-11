class FieldModel {
  final String id;
  final String? userId;
  final String? fieldName;
  final Map<String, dynamic>? location; // jsonb
  final double? area;
  final String? ownershipDocument;
  final DateTime? createdAt;

  FieldModel({
    required this.id,
    this.userId,
    this.fieldName,
    this.location,
    this.area,
    this.ownershipDocument,
    this.createdAt,
  });

  factory FieldModel.fromMap(Map<String, dynamic> map) {
    return FieldModel(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      fieldName: map['field_name'] as String?,
      location: map['location'] as Map<String, dynamic>?,
      area: map['area'] != null
          ? double.tryParse(map['area'].toString())
          : null,
      ownershipDocument: map['ownership_document'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'field_name': fieldName,
      'location': location,
      'area': area,
      'ownership_document': ownershipDocument,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
