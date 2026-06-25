import 'package:uuid/uuid.dart';
import '../data/models/conversation_summary_model.dart';
import '../data/models/memory_model.dart';
import '../../chat/data/models/message_model.dart';
import 'memory_repository.dart';
import 'package:intl/intl.dart';

/// Service that creates daily conversation summaries and extracts memories
/// from chat conversations — runs entirely on-device
class ChatSummarizationService {
  final MemoryRepository _repository;
  static const _uuid = Uuid();

  ChatSummarizationService(this._repository);

  /// Create a daily summary from messages
  Future<void> createDailySummary(List<MessageModel> messages) async {
    if (messages.isEmpty) return;

    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Build summary from messages
    final userMessages = messages.where((m) => m.isUser).toList();
    final topics = _extractTopics(userMessages);
    final emotions = _detectEmotions(userMessages);

    final summary = ConversationSummaryModel(
      id: _uuid.v4(),
      date: today,
      summary: _buildSummaryText(userMessages, topics),
      tags: topics,
      primaryEmotion: emotions.isNotEmpty ? emotions.first : null,
      messageCount: messages.length,
      createdAt: DateTime.now(),
    );

    await _repository.saveSummary(summary);
  }

  /// Extract memories from a user message
  Future<void> extractAndSaveMemories(String userMessage) async {
    final memories = <MemoryModel>[];

    // Load existing memories for deduplication
    final existingMemories = await _repository.getAllMemories();
    final existingContents = existingMemories.map((m) => m.content.toLowerCase()).toSet();

    // === EXPLICIT REMEMBER COMMANDS ===
    final rememberMatch = RegExp(r'(?:remember that|remember) (.+)', caseSensitive: false).firstMatch(userMessage);
    if (rememberMatch != null) {
      final fact = rememberMatch.group(1)?.trim() ?? '';
      if (fact.length > 2 && !_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory('User explicitly asked to remember: $fact', MemoryType.daily, ['explicit', 'memory', 'user_instruction']));
      }
    }

    // === PERSONAL INFORMATION ===

    // Check for name
    final nameMatch = RegExp(r'(?:my name is|remember my name is|i am|call me) (\w+)', caseSensitive: false).firstMatch(userMessage);
    if (nameMatch != null) {
      final fact = 'User\'s name is ${nameMatch.group(1)}';
      if (!_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory(fact, MemoryType.userProfile, ['name', 'personal']));
      }
      final profile = await _repository.getUserProfile();
      await _repository.saveUserProfile(profile.copyWith(name: nameMatch.group(1)));
    }

    // Check for nickname
    final nickMatch = RegExp(r'call me (\w+)', caseSensitive: false).firstMatch(userMessage);
    if (nickMatch != null) {
      final fact = 'User wants to be called ${nickMatch.group(1)}';
      if (!_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory(fact, MemoryType.userProfile, ['nickname', 'personal']));
      }
      final profile = await _repository.getUserProfile();
      await _repository.saveUserProfile(profile.copyWith(nickname: nickMatch.group(1)));
    }

    // Check for birthday
    final bdayMatch = RegExp(r'my birthday is (.+?)(?:\.|$)', caseSensitive: false).firstMatch(userMessage);
    if (bdayMatch != null) {
      final fact = 'User\'s birthday is ${bdayMatch.group(1)}';
      if (!_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory(fact, MemoryType.userProfile, ['birthday', 'personal', 'important date']));
      }
      final profile = await _repository.getUserProfile();
      await _repository.saveUserProfile(profile.copyWith(birthday: bdayMatch.group(1)?.trim()));
    }

    // Check for age
    final ageMatch = RegExp(r"i(?:'m| am) (\d{1,2}) years? old", caseSensitive: false).firstMatch(userMessage);
    if (ageMatch != null) {
      final fact = 'User is ${ageMatch.group(1)} years old';
      if (!_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory(fact, MemoryType.userProfile, ['age', 'personal']));
      }
    }

    // === PREFERENCES & LIKES ===

    // Check for likes/loves
    final likeMatch = RegExp(r'i (?:love|like|enjoy|adore) (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (likeMatch != null) {
      final liked = likeMatch.group(1)?.trim() ?? '';
      if (liked.length > 2 && liked.length < 50) {
        final fact = 'User likes $liked';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.userProfile, ['likes', 'preference', ...liked.split(' ')]));
        }
      }
    }

    // Check for favorite things
    final favMatch = RegExp(r'my (?:favorite|fav|favourite) (\w+) is (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (favMatch != null) {
      final category = favMatch.group(1)?.trim() ?? '';
      final value = favMatch.group(2)?.trim() ?? '';
      if (value.length > 1 && value.length < 50) {
        final fact = 'User\'s favorite $category is $value';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.userProfile, ['favorite', category, 'preference']));
        }
      }
    }

    // Check for dislikes
    final dislikeMatch = RegExp(r"i (?:hate|dislike|don't like|can't stand) (.+?)(?:\.|!|$)", caseSensitive: false).firstMatch(userMessage);
    if (dislikeMatch != null) {
      final disliked = dislikeMatch.group(1)?.trim() ?? '';
      if (disliked.length > 2 && disliked.length < 50) {
        final fact = 'User dislikes $disliked';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.userProfile, ['dislikes', 'preference', ...disliked.split(' ')]));
        }
      }
    }

    // === WORK & EDUCATION ===

    // Check for work/job mentions
    final workMatch = RegExp(r'i (?:work as|am a|work at|work in) (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (workMatch != null) {
      final fact = 'User works as/at ${workMatch.group(1)}';
      if (!_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory(fact, MemoryType.userProfile, ['work', 'job', 'occupation']));
      }
      final profile = await _repository.getUserProfile();
      await _repository.saveUserProfile(profile.copyWith(occupation: workMatch.group(1)?.trim()));
    }

    // Check for study/education
    final studyMatch = RegExp(r'i (?:study|am studying|am a student at|go to) (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (studyMatch != null) {
      final fact = 'User studies at/in ${studyMatch.group(1)}';
      if (!_isDuplicate(fact, existingContents)) {
        memories.add(_createMemory(fact, MemoryType.userProfile, ['study', 'education', 'school']));
      }
    }

    // === FOOD PREFERENCES ===

    final foodMatch = RegExp(r'i (?:love|like) (?:eating|to eat) (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (foodMatch != null) {
      final food = foodMatch.group(1)?.trim() ?? '';
      if (food.length > 1 && food.length < 40) {
        final fact = 'User loves eating $food';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.userProfile, ['food', 'preference', food]));
          final profile = await _repository.getUserProfile();
          final updatedFoods = [...profile.favoriteFoods, food];
          await _repository.saveUserProfile(profile.copyWith(favoriteFoods: updatedFoods));
        }
      }
    }

    // === HOBBIES & ACTIVITIES ===

    final hobbyMatch = RegExp(r'(?:my hobby is|i (?:enjoy|love) doing|i like to) (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (hobbyMatch != null) {
      final hobby = hobbyMatch.group(1)?.trim() ?? '';
      if (hobby.length > 2 && hobby.length < 50) {
        final fact = 'User enjoys $hobby';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.userProfile, ['hobby', 'activity', hobby]));
          final profile = await _repository.getUserProfile();
          final updatedHobbies = [...profile.hobbies, hobby];
          await _repository.saveUserProfile(profile.copyWith(hobbies: updatedHobbies));
        }
      }
    }

    // === IMPLICIT ACTIVITIES (e.g. "I went to the gym") ===

    final activityMatch = RegExp(r'i (?:went to|visited|was at) (?:the )?(.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (activityMatch != null) {
      final place = activityMatch.group(1)?.trim() ?? '';
      if (place.length > 2 && place.length < 40) {
        final fact = 'User went to $place';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.daily, ['activity', 'outing', place]));
        }
      }
    }

    // === RELATIONSHIPS & PEOPLE ===

    final personPatterns = [
      RegExp(r'my (?:friend|best friend|bff) (\w+)', caseSensitive: false),
      RegExp(r'my (?:boyfriend|girlfriend|partner|husband|wife) (\w+)', caseSensitive: false),
      RegExp(r'my (?:pet|dog|cat) (?:is )?(?:named |called )?(\w+)', caseSensitive: false),
    ];
    final personLabels = ['friend', 'partner', 'pet'];
    for (var i = 0; i < personPatterns.length; i++) {
      final match = personPatterns[i].firstMatch(userMessage);
      if (match != null) {
        final name = match.group(1)?.trim() ?? '';
        final fact = 'User\'s ${personLabels[i]} is named $name';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.relationship, [personLabels[i], 'people', name]));
        }
      }
    }

    // === TRAVEL ===

    final travelMatch = RegExp(r'i (?:went to|visited|traveled to|came from|live in|am from) (.+?)(?:\.|!|$)', caseSensitive: false).firstMatch(userMessage);
    if (travelMatch != null) {
      final place = travelMatch.group(1)?.trim() ?? '';
      if (place.length > 2 && place.length < 40) {
        final fact = 'User mentioned $place (travel/location)';
        if (!_isDuplicate(fact, existingContents)) {
          memories.add(_createMemory(fact, MemoryType.daily, ['travel', 'location', place]));
        }
      }
    }

    // === EMOTIONAL CONTENT ===

    if (_containsEmotion(userMessage, ['sad', 'crying', 'depressed', 'unhappy', 'miserable', 'upset'])) {
      memories.add(_createMemory(
        'User was feeling sad: "${_truncate(userMessage, 100)}"',
        MemoryType.emotional,
        ['sad', 'support', 'emotional'],
        emotion: 'sad',
      ));
    } else if (_containsEmotion(userMessage, ['happy', 'excited', 'great', 'amazing', 'wonderful', 'fantastic'])) {
      memories.add(_createMemory(
        'User was feeling happy: "${_truncate(userMessage, 100)}"',
        MemoryType.emotional,
        ['happy', 'joy', 'emotional'],
        emotion: 'happy',
      ));
    } else if (_containsEmotion(userMessage, ['stressed', 'anxious', 'worried', 'overwhelmed', 'tired', 'exhausted'])) {
      memories.add(_createMemory(
        'User was feeling stressed: "${_truncate(userMessage, 100)}"',
        MemoryType.emotional,
        ['stressed', 'support', 'emotional'],
        emotion: 'stressed',
      ));
    } else if (_containsEmotion(userMessage, ['lonely', 'alone', 'nobody', 'no one', 'miss someone'])) {
      memories.add(_createMemory(
        'User was feeling lonely: "${_truncate(userMessage, 100)}"',
        MemoryType.emotional,
        ['lonely', 'support', 'emotional'],
        emotion: 'lonely',
      ));
    }

    // Save all extracted memories
    for (final memory in memories) {
      await _repository.saveMemory(memory);
    }
  }

  /// Check if a similar memory already exists
  bool _isDuplicate(String newFact, Set<String> existingContents) {
    final normalized = newFact.toLowerCase().trim();
    // Exact or very-close match
    for (final existing in existingContents) {
      if (existing == normalized) return true;
      // Check if the core information is already stored
      if (normalized.length > 10 && existing.contains(normalized.substring(0, (normalized.length * 0.7).round()))) {
        return true;
      }
    }
    return false;
  }

  MemoryModel _createMemory(
    String content,
    MemoryType type,
    List<String> tags, {
    String? emotion,
  }) {
    return MemoryModel(
      id: _uuid.v4(),
      type: type,
      content: content,
      tags: tags,
      createdAt: DateTime.now(),
      emotion: emotion,
    );
  }

  List<String> _extractTopics(List<MessageModel> messages) {
    final topics = <String>{};
    final topicPatterns = {
      'work': RegExp(r'\b(work|job|office|boss|meeting|project)\b', caseSensitive: false),
      'food': RegExp(r'\b(food|eat|dinner|lunch|breakfast|cook|recipe|hungry)\b', caseSensitive: false),
      'health': RegExp(r'\b(health|sick|doctor|medicine|exercise|gym|sleep)\b', caseSensitive: false),
      'family': RegExp(r'\b(family|mom|dad|brother|sister|parent|mother|father)\b', caseSensitive: false),
      'love': RegExp(r'\b(love|miss|heart|romantic|date|relationship)\b', caseSensitive: false),
      'hobby': RegExp(r'\b(hobby|game|music|movie|book|read|play|watch|sport)\b', caseSensitive: false),
      'stress': RegExp(r'\b(stress|anxious|worried|tired|exhausted|overwhelm)\b', caseSensitive: false),
      'motivation': RegExp(r'\b(motivat|inspire|goal|dream|achieve|success)\b', caseSensitive: false),
    };

    for (final msg in messages) {
      for (final entry in topicPatterns.entries) {
        if (entry.value.hasMatch(msg.content)) {
          topics.add(entry.key);
        }
      }
    }

    return topics.toList();
  }

  List<String> _detectEmotions(List<MessageModel> messages) {
    final emotions = <String>[];
    for (final msg in messages) {
      if (_containsEmotion(msg.content, ['happy', 'great', 'amazing', 'wonderful', 'love'])) {
        emotions.add('happy');
      }
      if (_containsEmotion(msg.content, ['sad', 'upset', 'crying', 'depressed'])) {
        emotions.add('sad');
      }
      if (_containsEmotion(msg.content, ['stressed', 'anxious', 'worried', 'overwhelmed'])) {
        emotions.add('stressed');
      }
    }
    return emotions;
  }

  bool _containsEmotion(String text, List<String> keywords) {
    final lower = text.toLowerCase();
    return keywords.any((k) => lower.contains(k));
  }

  String _buildSummaryText(List<MessageModel> messages, List<String> topics) {
    final msgCount = messages.length;
    final topicStr = topics.isNotEmpty ? topics.join(', ') : 'general conversation';
    return 'User sent $msgCount messages. Topics discussed: $topicStr.';
  }

  String _truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}
