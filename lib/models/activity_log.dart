class ActivityLog {
  const ActivityLog({
    this.id,
    required this.bugId,
    required this.action,
    required this.timestamp,
  });

  final int? id;
  final String bugId;
  final String action;
  final String timestamp;

  ActivityLog copyWith({
    int? id,
    String? bugId,
    String? action,
    String? timestamp,
  }) {
    return ActivityLog(
      id: id ?? this.id,
      bugId: bugId ?? this.bugId,
      action: action ?? this.action,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bug_id': bugId,
      'action': action,
      'timestamp': timestamp,
    };
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'] as int?,
      bugId: map['bug_id'] as String,
      action: map['action'] as String,
      timestamp: map['timestamp'] as String,
    );
  }
}
