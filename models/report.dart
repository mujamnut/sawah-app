class ReportModel {
  final String id;
  final String? reportType;
  final String? generatedBy; // uuid -> users.id
  final Map<String, dynamic>? data; // jsonb
  final DateTime? generatedAt;

  ReportModel({
    required this.id,
    this.reportType,
    this.generatedBy,
    this.data,
    this.generatedAt,
  });

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] as String,
      reportType: map['report_type'] as String?,
      generatedBy: map['generated_by'] as String?,
      data: map['data'] as Map<String, dynamic>?,
      generatedAt: map['generated_at'] != null
          ? DateTime.tryParse(map['generated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'report_type': reportType,
      'generated_by': generatedBy,
      'data': data,
      'generated_at': generatedAt?.toIso8601String(),
    };
  }
}
