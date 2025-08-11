class TaskModel {
  final String id;
  final String? fieldId;
  final String? staffId;
  final String? description;
  final String? taskType;
  final String? status; // 'pending' | 'in_progress' | 'completed'
  final DateTime? scheduledDate; // date
  final DateTime? completedDate; // date
  final DateTime? createdAt;

  TaskModel({
    required this.id,
    this.fieldId,
    this.staffId,
    this.description,
    this.taskType,
    this.status,
    this.scheduledDate,
    this.completedDate,
    this.createdAt,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      final str = v.toString();
      return DateTime.tryParse(str);
    }

    return TaskModel(
      id: map['id'] as String,
      fieldId: map['field_id'] as String?,
      staffId: map['staff_id'] as String?,
      description: map['description'] as String?,
      taskType: map['task_type'] as String?,
      status: map['status'] as String?,
      scheduledDate: parseDate(map['scheduled_date']),
      completedDate: parseDate(map['completed_date']),
      createdAt: parseDate(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    String? toDateString(DateTime? d) => d?.toIso8601String();
    return {
      'id': id,
      'field_id': fieldId,
      'staff_id': staffId,
      'description': description,
      'task_type': taskType,
      'status': status,
      'scheduled_date': toDateString(scheduledDate),
      'completed_date': toDateString(completedDate),
      'created_at': toDateString(createdAt),
    };
  }
}
