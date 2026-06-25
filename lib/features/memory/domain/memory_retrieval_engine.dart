import '../data/models/memory_model.dart';
import '../domain/memory_repository.dart';
import '../../../core/constants/app_constants.dart';

/// Smart memory retrieval engine using keyword matching + recency scoring
/// No vector database needed — works entirely offline
class MemoryRetrievalEngine {
  final MemoryRepository _repository;

  MemoryRetrievalEngine(this._repository);

  /// Stop words to filter out from keyword extraction
  static const _stopWords = {
    'i', 'me', 'my', 'we', 'our', 'you', 'your', 'he', 'she', 'it',
    'they', 'them', 'this', 'that', 'is', 'am', 'are', 'was', 'were',
    'be', 'been', 'being', 'have', 'has', 'had', 'do', 'does', 'did',
    'will', 'would', 'could', 'should', 'may', 'might', 'can', 'shall',
    'a', 'an', 'the', 'and', 'but', 'or', 'nor', 'not', 'no', 'so',
    'if', 'then', 'than', 'too', 'very', 'just', 'about', 'above',
    'after', 'before', 'between', 'into', 'through', 'during', 'with',
    'at', 'by', 'for', 'from', 'in', 'of', 'on', 'to', 'up', 'out',
    'off', 'over', 'under', 'again', 'further', 'once', 'here', 'there',
    'when', 'where', 'why', 'how', 'all', 'any', 'both', 'each',
    'few', 'more', 'most', 'some', 'such', 'what', 'which', 'who',
    'whom', 'these', 'those', 'own', 'same', 'other', 'only',
    'also', 'back', 'even', 'still', 'well', 'got', 'get', 'like',
    'really', 'know', 'think', 'want', 'need', 'tell', 'said',
    'hey', 'hi', 'hello', 'okay', 'ok', 'yeah', 'yes',
    'yuki', 'please', 'thanks', 'thank', 'much', 'many',
  };

  /// Extract meaningful keywords from a message
  List<String> extractKeywords(String message) {
    final words = message
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !_stopWords.contains(w))
        .toList();
    return words.toSet().toList(); // deduplicate
  }

  /// Detect user emotional state from message
  String? _detectUserEmotion(String message) {
    final lower = message.toLowerCase();
    if (_emotionWords['sad']!.any((w) => lower.contains(w))) return 'sad';
    if (_emotionWords['stressed']!.any((w) => lower.contains(w))) return 'stressed';
    if (_emotionWords['lonely']!.any((w) => lower.contains(w))) return 'lonely';
    if (_emotionWords['happy']!.any((w) => lower.contains(w))) return 'happy';
    return null;
  }

  static const _emotionWords = {
    'sad': ['sad', 'crying', 'depressed', 'unhappy', 'upset', 'hurt', 'pain'],
    'stressed': ['stressed', 'anxious', 'worried', 'overwhelmed', 'tired', 'exhausted'],
    'lonely': ['lonely', 'alone', 'nobody', 'miss someone', 'no one'],
    'happy': ['happy', 'great', 'awesome', 'excited', 'wonderful', 'amazing'],
  };

  /// Retrieve top N relevant memories for a given user message
  Future<List<MemoryModel>> retrieveRelevantMemories(String userMessage) async {
    final keywords = extractKeywords(userMessage);
    if (keywords.isEmpty) return [];

    final allMemories = await _repository.getAllMemories();
    if (allMemories.isEmpty) return [];

    final userEmotion = _detectUserEmotion(userMessage);

    // Score each memory
    final scored = allMemories.map((memory) {
      final keywordScore = _calculateKeywordScore(memory, keywords);
      final recencyScore = _calculateRecencyScore(memory);
      final typeBoost = _getTypeBoost(memory.type);

      // Emotional context boosting: if user is sad/stressed, boost "support" memories
      double emotionalBoost = 0.0;
      if (userEmotion != null && (userEmotion == 'sad' || userEmotion == 'stressed' || userEmotion == 'lonely')) {
        if (memory.tags.any((t) => t == 'support' || t == 'emotional' || t == 'happy')) {
          emotionalBoost = 0.2;
        }
        // Boost userProfile memories so Yuki can use personal details to comfort
        if (memory.type == MemoryType.userProfile) {
          emotionalBoost += 0.1;
        }
      }

      final totalScore = (keywordScore * 0.5) + (recencyScore * 0.2) + (typeBoost * 0.15) + (emotionalBoost * 0.15);

      return memory.copyWith(relevanceScore: totalScore);
    }).toList();

    // Sort by relevance score descending
    scored.sort((a, b) => b.relevanceScore.compareTo(a.relevanceScore));

    // Return top 5 with a minimum score threshold
    return scored
        .where((m) => m.relevanceScore > 0.03)
        .take(5)
        .toList();
  }

  /// Calculate keyword overlap score between memory and query keywords
  double _calculateKeywordScore(MemoryModel memory, List<String> keywords) {
    if (keywords.isEmpty) return 0.0;

    final memoryWords = <String>{};
    // Add content words
    memoryWords.addAll(
      memory.content.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length > 2),
    );
    // Add tags
    memoryWords.addAll(memory.tags.map((t) => t.toLowerCase()));

    int matches = 0;
    for (final keyword in keywords) {
      if (memoryWords.any((w) => w.contains(keyword) || keyword.contains(w))) {
        matches++;
      }
    }

    return matches / keywords.length;
  }

  /// Calculate recency score (newer = higher score)
  double _calculateRecencyScore(MemoryModel memory) {
    final daysSince = DateTime.now().difference(memory.createdAt).inDays;
    return 1.0 / (daysSince + 1); // Decays over time
  }

  /// Boost certain memory types
  double _getTypeBoost(MemoryType type) {
    switch (type) {
      case MemoryType.userProfile:
        return 1.0; // Always important
      case MemoryType.relationship:
        return 0.8;
      case MemoryType.emotional:
        return 0.6;
      case MemoryType.daily:
        return 0.4;
    }
  }

  /// Format memories for AI context injection
  String formatMemoriesForContext(List<MemoryModel> memories) {
    if (memories.isEmpty) return 'No relevant memories found.';

    return memories.asMap().entries.map((entry) {
      final i = entry.key + 1;
      final m = entry.value;
      return '$i. [${m.type.name}] ${m.content} (${_timeAgo(m.createdAt)})';
    }).join('\n');
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}
