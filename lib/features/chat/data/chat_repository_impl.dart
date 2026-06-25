import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/groq_service.dart';
import '../../memory/domain/token_optimization_engine.dart';
import '../../memory/domain/chat_summarization_service.dart';
import '../../memory/domain/memory_repository.dart';
import '../domain/chat_repository.dart';
import '../domain/personality_engine.dart';
import '../domain/relationship_score.dart';
import 'models/message_model.dart';
import '../../reminders/domain/reminder_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final GroqService _groqService;
  final TokenOptimizationEngine _tokenEngine;
  final ChatSummarizationService _summarizationService;
  final MemoryRepository _memoryRepository;
  final PersonalityEngine _personalityEngine;
  final RelationshipScore _relationshipScore;
  final ReminderRepository _reminderRepository = ReminderRepository();

  PersonalityEngine get personalityEngine => _personalityEngine;

  static const _uuid = Uuid();

  ChatRepositoryImpl({
    required GroqService groqService,
    required TokenOptimizationEngine tokenEngine,
    required ChatSummarizationService summarizationService,
    required MemoryRepository memoryRepository,
    required PersonalityEngine personalityEngine,
    required RelationshipScore relationshipScore,
  })  : _groqService = groqService,
        _tokenEngine = tokenEngine,
        _summarizationService = summarizationService,
        _memoryRepository = memoryRepository,
        _personalityEngine = personalityEngine,
        _relationshipScore = relationshipScore;

  Box get _messagesBox => Hive.box(AppConstants.messagesBox);

  @override
  Future<List<MessageModel>> getMessages() async {
    final messages = <MessageModel>[];
    for (final value in _messagesBox.values) {
      try {
        messages.add(MessageModel.fromJson(jsonDecode(value as String)));
      } catch (_) {}
    }
    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  @override
  Future<void> saveMessage(MessageModel message) async {
    await _messagesBox.put(message.id, jsonEncode(message.toJson()));
  }

  @override
  Future<String> sendMessageToYuki(String userMessage) async {
    // 1. Save user message
    final userMsg = MessageModel(
      id: _uuid.v4(),
      content: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
    );
    await saveMessage(userMsg);

    // 2. Adjust Yuki's mood based on user message
    _personalityEngine.adjustMoodFromMessage(userMessage);

    // 3. Extract and save memories from user message
    await _summarizationService.extractAndSaveMemories(userMessage);

    // 4. Get recent messages for context
    final allMessages = await getMessages();

    // 5. Get user profile
    final userProfile = await _memoryRepository.getUserProfile();

    // 6. Build optimized context (system prompt + memories + last 10 msgs)
    final groqMessages = await _tokenEngine.buildOptimizedContext(
      currentMessage: userMessage,
      recentMessages: allMessages,
      userProfile: userProfile,
      personalityEngine: _personalityEngine,
      relationshipScore: _relationshipScore,
    );

    // 7. Send to Groq API
    String response = await _groqService.sendMessage(messages: groqMessages);

    // 8. Parse Reminders
    final reminderRegex = RegExp(r'<REMINDER\|([^|]+)\|([^>]+)>');
    final matches = reminderRegex.allMatches(response);
    for (final match in matches) {
      final task = match.group(1)?.trim();
      final timeStr = match.group(2)?.trim();
      if (task != null && timeStr != null) {
        try {
          final dateTime = DateTime.parse(timeStr);
          await _reminderRepository.addReminder(task, dateTime);
        } catch (_) {}
      }
      response = response.replaceAll(match.group(0)!, '').trim();
    }

    // 9. Save Yuki's response
    final yukiMsg = MessageModel(
      id: _uuid.v4(),
      content: response,
      isUser: false,
      timestamp: DateTime.now(),
    );
    await saveMessage(yukiMsg);

    // 10. Evolve Yuki's mood from her own response
    _personalityEngine.adjustMoodFromYukiResponse(response);

    // 11. Update relationship score
    _relationshipScore.onMessageSent();
    await _relationshipScore.save();

    return response;
  }

  @override
  Future<void> clearMessages() async {
    await _messagesBox.clear();
  }
}
