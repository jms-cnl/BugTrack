class Bug {
  const Bug({
    this.id,
    required this.bugId,
    required this.title,
    required this.description,
    required this.severity,
    required this.status,
    required this.reporter,
    this.assignedTo,
    this.resolutionNotes,
    this.screenshotPath,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String bugId;
  final String title;
  final String description;
  final String severity;
  final String status;
  final String reporter;
  final String? assignedTo;
  final String? resolutionNotes;
  final String? screenshotPath;
  final String createdAt;
  final String updatedAt;

  Bug copyWith({
    int? id,
    String? bugId,
    String? title,
    String? description,
    String? severity,
    String? status,
    String? reporter,
    String? assignedTo,
    String? resolutionNotes,
    String? screenshotPath,
    String? createdAt,
    String? updatedAt,
    bool clearAssignedTo = false,
    bool clearResolutionNotes = false,
    bool clearScreenshot = false,
  }) {
    return Bug(
      id: id ?? this.id,
      bugId: bugId ?? this.bugId,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      reporter: reporter ?? this.reporter,
      assignedTo: clearAssignedTo ? null : (assignedTo ?? this.assignedTo),
      resolutionNotes: clearResolutionNotes
          ? null
          : (resolutionNotes ?? this.resolutionNotes),
      screenshotPath: clearScreenshot
          ? null
          : (screenshotPath ?? this.screenshotPath),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bug_id': bugId,
      'title': title,
      'description': description,
      'severity': severity,
      'status': status,
      'reporter': reporter,
      'assigned_to': assignedTo,
      'resolution_notes': resolutionNotes,
      'screenshot_path': screenshotPath,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory Bug.fromMap(Map<String, dynamic> map) {
    return Bug(
      id: map['id'] as int?,
      bugId: map['bug_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      severity: map['severity'] as String,
      status: map['status'] as String,
      reporter: map['reporter'] as String,
      assignedTo: map['assigned_to'] as String?,
      resolutionNotes: map['resolution_notes'] as String?,
      screenshotPath: map['screenshot_path'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}