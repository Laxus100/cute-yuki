class MessageModel {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final String? reaction;
  final bool isVoice;
  final bool isNotification;

  MessageModel({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.reaction,
    this.isVoice = false,
    this.isNotification = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        'reaction': reaction,
        'isVoice': isVoice,
        'isNotification': isNotification,
      };

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'] as String,
        content: json['content'] as String,
        isUser: json['isUser'] as bool,
        timestamp: DateTime.parse(json['timestamp'] as String),
        reaction: json['reaction'] as String?,
        isVoice: json['isVoice'] as bool? ?? false,
        isNotification: json['isNotification'] as bool? ?? false,
      );

  MessageModel copyWith({
    String? id,
    String? content,
    bool? isUser,
    DateTime? timestamp,
    String? reaction,
    bool? isVoice,
    bool? isNotification,
  }) {
    return MessageModel(
      id: id ?? this.id,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      reaction: reaction ?? this.reaction,
      isVoice: isVoice ?? this.isVoice,
      isNotification: isNotification ?? this.isNotification,
    );
  }
}
