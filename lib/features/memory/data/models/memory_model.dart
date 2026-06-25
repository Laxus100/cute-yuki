enum MemoryType {
  userProfile,
  relationship,
  daily,
  emotional,
}

class MemoryModel {
  final String id;
  final MemoryType type;
  final String content;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final double relevanceScore;
  final String? emotion;
  final String? category;

  MemoryModel({
    required this.id,
    required this.type,
    required this.content,
    required this.tags,
    required this.createdAt,
    this.updatedAt,
    this.relevanceScore = 0.0,
    this.emotion,
    this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.index,
        'content': content,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'relevanceScore': relevanceScore,
        'emotion': emotion,
        'category': category,
      };

  factory MemoryModel.fromJson(Map<String, dynamic> json) => MemoryModel(
        id: json['id'] as String,
        type: MemoryType.values[json['type'] as int],
        content: json['content'] as String,
        tags: List<String>.from(json['tags'] as List),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
        relevanceScore: (json['relevanceScore'] as num?)?.toDouble() ?? 0.0,
        emotion: json['emotion'] as String?,
        category: json['category'] as String?,
      );

  MemoryModel copyWith({
    String? id,
    MemoryType? type,
    String? content,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? relevanceScore,
    String? emotion,
    String? category,
  }) {
    return MemoryModel(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      relevanceScore: relevanceScore ?? this.relevanceScore,
      emotion: emotion ?? this.emotion,
      category: category ?? this.category,
    );
  }
}
