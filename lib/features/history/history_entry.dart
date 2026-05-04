class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.createdAt,
    required this.intent,
    required this.summary,
    required this.advice,
    required this.triageLevel,
  });

  final String id;
  final DateTime createdAt;
  final String intent;
  final String summary;
  final String advice;
  final String triageLevel;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'intent': intent,
      'summary': summary,
      'advice': advice,
      'triageLevel': triageLevel,
    };
  }

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      intent: json['intent'] as String,
      summary: json['summary'] as String,
      advice: json['advice'] as String,
      triageLevel: json['triageLevel'] as String,
    );
  }
}
