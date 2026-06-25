import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';

class RelationshipScore {
  int daysTogether;
  int totalMessages;
  int specialMemories;
  double bondLevel; // 1.0 to 5.0
  double friendshipLevel; // 0.0 to 100.0
  double trustLevel; // 0.0 to 100.0
  DateTime firstMeetDate;

  RelationshipScore({
    this.daysTogether = 0,
    this.totalMessages = 0,
    this.specialMemories = 0,
    this.bondLevel = 1.0,
    this.friendshipLevel = 10.0,
    this.trustLevel = 10.0,
    DateTime? firstMeetDate,
  }) : firstMeetDate = firstMeetDate ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'daysTogether': daysTogether,
        'totalMessages': totalMessages,
        'specialMemories': specialMemories,
        'bondLevel': bondLevel,
        'friendshipLevel': friendshipLevel,
        'trustLevel': trustLevel,
        'firstMeetDate': firstMeetDate.toIso8601String(),
      };

  factory RelationshipScore.fromJson(Map<String, dynamic> json) {
    return RelationshipScore(
      daysTogether: json['daysTogether'] as int? ?? 0,
      totalMessages: json['totalMessages'] as int? ?? 0,
      specialMemories: json['specialMemories'] as int? ?? 0,
      bondLevel: (json['bondLevel'] as num?)?.toDouble() ?? 1.0,
      friendshipLevel: (json['friendshipLevel'] as num?)?.toDouble() ?? 10.0,
      trustLevel: (json['trustLevel'] as num?)?.toDouble() ?? 10.0,
      firstMeetDate: json['firstMeetDate'] != null
          ? DateTime.parse(json['firstMeetDate'] as String)
          : DateTime.now(),
    );
  }

  factory RelationshipScore.initial() => RelationshipScore();

  /// Update relationship metrics after each message exchange
  void onMessageSent() {
    totalMessages++;
    
    // Update days together
    daysTogether = DateTime.now().difference(firstMeetDate).inDays;
    
    // Friendship grows with messages
    friendshipLevel = (friendshipLevel + 0.1).clamp(0.0, 100.0);
    
    // Trust grows slowly
    trustLevel = (trustLevel + 0.05).clamp(0.0, 100.0);
    
    // Bond level based on overall engagement
    _recalculateBondLevel();
  }

  void addSpecialMemory() {
    specialMemories++;
    bondLevel = (bondLevel + 0.1).clamp(1.0, 5.0);
  }

  void _recalculateBondLevel() {
    // Bond level based on messages, days, and trust
    double score = 1.0;
    score += (totalMessages / 100).clamp(0.0, 1.5);
    score += (daysTogether / 30).clamp(0.0, 1.0);
    score += (trustLevel / 100).clamp(0.0, 1.0);
    score += (specialMemories / 10).clamp(0.0, 0.5);
    bondLevel = score.clamp(1.0, 5.0);
  }

  String get bondLevelText {
    if (bondLevel >= 4.5) return 'Soulmates';
    if (bondLevel >= 3.5) return 'Best Friends';
    if (bondLevel >= 2.5) return 'Close Friends';
    if (bondLevel >= 1.5) return 'Friends';
    return 'Getting to Know';
  }

  String toSummary() {
    return '''Days Together: $daysTogether
Total Messages: $totalMessages
Bond Level: ${bondLevel.toStringAsFixed(1)}/5.0 ($bondLevelText)
Special Memories: $specialMemories''';
  }

  /// Save to Hive
  Future<void> save() async {
    final box = Hive.box(AppConstants.relationshipBox);
    await box.put('score', jsonEncode(toJson()));
  }

  /// Load from Hive
  static RelationshipScore load() {
    try {
      final box = Hive.box(AppConstants.relationshipBox);
      final data = box.get('score');
      if (data == null) return RelationshipScore.initial();
      return RelationshipScore.fromJson(jsonDecode(data as String));
    } catch (_) {
      return RelationshipScore.initial();
    }
  }
}
