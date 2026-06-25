import '../../../core/constants/app_constants.dart';
import '../../../core/constants/prompt_templates.dart';
import '../../../core/services/groq_service.dart';
import '../../../core/services/location_service.dart';
import '../../chat/data/models/message_model.dart';
import '../../chat/domain/personality_engine.dart';
import '../../chat/domain/relationship_score.dart';
import '../data/models/memory_model.dart';
import '../data/models/user_profile_model.dart';
import 'memory_retrieval_engine.dart';

/// Token optimization engine that builds compressed AI context
/// Goal: Keep total input tokens under ~1,500 for cost efficiency
class TokenOptimizationEngine {
  final MemoryRetrievalEngine _retrievalEngine;
  final LocationService _locationService;

  TokenOptimizationEngine({
    required MemoryRetrievalEngine retrievalEngine,
    required LocationService locationService,
  })  : _retrievalEngine = retrievalEngine,
        _locationService = locationService;

  /// Build the complete optimized context for a Groq request
  /// Context Structure:
  /// System Prompt + User Profile Summary + Relevant Memories +
  /// Last 10 Messages + Current User Message
  Future<List<GroqMessage>> buildOptimizedContext({
    required String currentMessage,
    required List<MessageModel> recentMessages,
    required UserProfileModel userProfile,
    required PersonalityEngine personalityEngine,
    required RelationshipScore relationshipScore,
  }) async {
    // 1. Retrieve relevant memories based on current message
    final relevantMemories =
        await _retrievalEngine.retrieveRelevantMemories(currentMessage);
    final memoriesContext =
        _retrievalEngine.formatMemoriesForContext(relevantMemories);

    // 2. Build system prompt with all context
    final systemPrompt = PromptTemplates.systemPrompt(
      mood: personalityEngine.currentMood.displayName,
      userProfile: userProfile.toSummary(),
      relevantMemories: memoriesContext,
      location: _locationService.locationString,
      currentTime: _locationService.currentTime,
      currentDate: _locationService.currentDate,
      relationshipInfo: relationshipScore.toSummary(),
    );

    // 3. Build messages list
    final messages = <GroqMessage>[];

    // System prompt
    messages.add(GroqMessage(role: 'system', content: systemPrompt));

    // Last N recent messages (already limited)
    final recent = recentMessages.length > AppConstants.maxRecentMessages
        ? recentMessages.sublist(
            recentMessages.length - AppConstants.maxRecentMessages)
        : recentMessages;

    for (final msg in recent) {
      messages.add(GroqMessage(
        role: msg.isUser ? 'user' : 'assistant',
        content: msg.content,
      ));
    }

    // Current message
    messages.add(GroqMessage(role: 'user', content: currentMessage));

    return messages;
  }

  /// Estimate token count (rough: ~4 chars per token)
  int estimateTokens(List<GroqMessage> messages) {
    int totalChars = 0;
    for (final msg in messages) {
      totalChars += msg.content.length;
    }
    return (totalChars / 4).ceil();
  }
}
