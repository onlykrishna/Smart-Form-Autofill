class FormHistoryModel {
  final int? id;
  final String fieldName;
  final String fieldValue;
  final String fieldType;
  int usageCount;
  final DateTime lastUsed;

  FormHistoryModel({
    this.id,
    required this.fieldName,
    required this.fieldValue,
    this.fieldType = 'text',
    this.usageCount = 1,
    required this.lastUsed,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'field_name': fieldName,
      'field_value': fieldValue,
      'field_type': fieldType,
      'usage_count': usageCount,
      'last_used': lastUsed.toIso8601String(),
    };
  }

  factory FormHistoryModel.fromMap(Map<String, dynamic> map) {
    return FormHistoryModel(
      id: map['id'] as int?,
      fieldName: map['field_name'] as String? ?? '',
      fieldValue: map['field_value'] as String? ?? '',
      fieldType: map['field_type'] as String? ?? 'text',
      usageCount: map['usage_count'] as int? ?? 1,
      lastUsed:
          DateTime.tryParse(map['last_used'] as String? ?? '') ?? DateTime.now(),
    );
  }

  FormHistoryModel copyWith({
    int? id,
    String? fieldName,
    String? fieldValue,
    String? fieldType,
    int? usageCount,
    DateTime? lastUsed,
  }) {
    return FormHistoryModel(
      id: id ?? this.id,
      fieldName: fieldName ?? this.fieldName,
      fieldValue: fieldValue ?? this.fieldValue,
      fieldType: fieldType ?? this.fieldType,
      usageCount: usageCount ?? this.usageCount,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  @override
  String toString() =>
      'FormHistoryModel(field: $fieldName, value: $fieldValue, count: $usageCount)';
}
