class NotebookEntry {
  final String id;
  final String experimentName;
  final String observation;
  final String conclusion;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NotebookEntry({
    required this.id,
    required this.experimentName,
    required this.observation,
    required this.conclusion,
    required this.createdAt,
    required this.updatedAt,
  });

  NotebookEntry copyWith({
    String? experimentName,
    String? observation,
    String? conclusion,
    DateTime? updatedAt,
  }) {
    return NotebookEntry(
      id: id,
      experimentName: experimentName ?? this.experimentName,
      observation: observation ?? this.observation,
      conclusion: conclusion ?? this.conclusion,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'experimentName': experimentName,
        'observation': observation,
        'conclusion': conclusion,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NotebookEntry.fromJson(Map<String, dynamic> json) {
    return NotebookEntry(
      id: json['id'] as String? ?? '',
      experimentName: json['experimentName'] as String? ?? '',
      observation: json['observation'] as String? ?? '',
      conclusion: json['conclusion'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
