class HistoryLog {
  final String id;
  final String? userId;
  final String? actionType;
  final String? description;
  final DateTime? timestamp;

  HistoryLog({
    required this.id,
    this.userId,
    this.actionType,
    this.description,
    this.timestamp,
  });

  factory HistoryLog.fromMap(Map<String, dynamic> map) {
    return HistoryLog(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      actionType: map['action_type'] as String?,
      description: map['description'] as String?,
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'action_type': actionType,
      'description': description,
      'timestamp': timestamp?.toIso8601String(),
    };
  }
}
