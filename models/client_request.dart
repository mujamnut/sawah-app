class ClientRequest {
  final String id;
  final String? clientId;
  final String? subject;
  final String? message;
  final String? status; // unread | in_progress | resolved
  final DateTime? createdAt;

  ClientRequest({
    required this.id,
    this.clientId,
    this.subject,
    this.message,
    this.status,
    this.createdAt,
  });

  factory ClientRequest.fromMap(Map<String, dynamic> map) {
    return ClientRequest(
      id: map['id'] as String,
      clientId: map['client_id'] as String?,
      subject: map['subject'] as String?,
      message: map['message'] as String?,
      status: map['status'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'subject': subject,
      'message': message,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
