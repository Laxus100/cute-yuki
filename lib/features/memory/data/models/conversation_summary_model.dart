class ConversationSummaryModel {
  final String id;
  final String date;
  final String summary;
  final List<String> tags;
  final String? primaryEmotion;
  final int messageCount;
  final DateTime createdAt;

  ConversationSummaryModel({
    required this.id,
    required this.date,
    required this.summary,
    required this.tags,
    this.primaryEmotion,
    this.messageCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'summary': summary,
        'tags': tags,
        'primaryEmotion': primaryEmotion,
        'messageCount': messageCount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ConversationSummaryModel.fromJson(Map<String, dynamic> json) =>
      ConversationSummaryModel(
        id: json['id'] as String,
        date: json['date'] as String,
        summary: json['summary'] as String,
        tags: List<String>.from(json['tags'] as List),
        primaryEmotion: json['primaryEmotion'] as String?,
        messageCount: json['messageCount'] as int? ?? 0,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
