import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/groq_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../../memory/data/memory_repository_impl.dart';
import '../../../memory/domain/memory_repository.dart';
import '../../../memory/domain/memory_retrieval_engine.dart';
import '../../../memory/domain/token_optimization_engine.dart';
import '../../../memory/domain/chat_summarization_service.dart';
import '../../data/chat_repository_impl.dart';
import '../../data/models/message_model.dart';
import '../../domain/personality_engine.dart';
import '../../domain/relationship_score.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../memory/presentation/memory_provider.dart';
import '../../../reminders/presentation/reminder_provider.dart';
import '../../../reminders/domain/reminder_repository.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../domain/proactive_messaging_service.dart';

// ========== Core Providers ==========

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  return MemoryRepositoryImpl();
});

final memoryRetrievalEngineProvider = Provider<MemoryRetrievalEngine>((ref) {
  return MemoryRetrievalEngine(ref.read(memoryRepositoryProvider));
});

final tokenOptimizationEngineProvider = Provider<TokenOptimizationEngine>((ref) {
  return TokenOptimizationEngine(
    retrievalEngine: ref.read(memoryRetrievalEngineProvider),
    locationService: ref.read(locationServiceProvider),
  );
});

final chatSummarizationServiceProvider = Provider<ChatSummarizationService>((ref) {
  return ChatSummarizationService(ref.read(memoryRepositoryProvider));
});

final personalityEngineProvider =
    StateNotifierProvider<PersonalityEngineNotifier, YukiMood>((ref) {
  return PersonalityEngineNotifier();
});

final relationshipScoreProvider =
    StateNotifierProvider<RelationshipScoreNotifier, RelationshipScore>((ref) {
  return RelationshipScoreNotifier();
});

// ========== Chat Providers ==========

class ChatState {
  final List<MessageModel> messages;
  final bool isLoading;
  final bool isTyping;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isTyping = false,
    this.error,
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    bool? isTyping,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isTyping: isTyping ?? this.isTyping,
      error: error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;
  ChatRepositoryImpl? _repository;

  ChatNotifier(this._ref) : super(const ChatState());

  Future<void> _ensureRepository() async {
    if (_repository != null) return;

    final apiKey = await SecureStorageService.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      state = state.copyWith(error: 'Please set your Groq API key in Settings');
      return;
    }

    final groqService = GroqService(apiKey: apiKey);
    final personalityEngine = PersonalityEngine();
    final relationshipScore = RelationshipScore.load();

    // Update parent providers
    _ref.read(relationshipScoreProvider.notifier).updateScore(relationshipScore);

    _repository = ChatRepositoryImpl(
      groqService: groqService,
      tokenEngine: _ref.read(tokenOptimizationEngineProvider),
      summarizationService: _ref.read(chatSummarizationServiceProvider),
      memoryRepository: _ref.read(memoryRepositoryProvider),
      personalityEngine: personalityEngine,
      relationshipScore: relationshipScore,
    );

    // Sync personality engine mood with provider
    _ref.read(personalityEngineProvider.notifier).syncFromEngine(personalityEngine);
  }

  Future<void> _syncNotificationsAndProactiveMessages() async {
    final now = DateTime.now();
    
    // 1. Sync Reminders
    final reminders = await ReminderRepository().getReminders();
    final pastReminders = reminders.where((r) => r.dateTime.isBefore(now));
    
    final existingMessages = await _repository!.getMessages();
    final existingNotificationIds = existingMessages
        .where((m) => m.isNotification)
        .map((m) => m.id)
        .toSet();

    for (final reminder in pastReminders) {
      if (!existingNotificationIds.contains(reminder.id)) {
        final message = MessageModel(
          id: reminder.id, // Use reminder id to prevent duplicates
          content: '❤️ Reminder: ${reminder.title}',
          isUser: false,
          timestamp: reminder.dateTime,
          isNotification: true,
        );
        await _repository!.saveMessage(message);
      }
    }

    // 2. Sync Proactive Messages
    await ProactiveMessagingService.syncProactiveMessages(
      (msg) => _repository!.saveMessage(msg),
    );
  }

  Future<void> loadMessages() async {
    await _ensureRepository();
    if (_repository == null) return;

    try {
      await _syncNotificationsAndProactiveMessages();
      final messages = await _repository!.getMessages();
      state = state.copyWith(messages: messages, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load messages');
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    await _ensureRepository();
    if (_repository == null) return;

    // Clear any previous errors
    state = state.copyWith(error: null, isTyping: true);

    try {
      // Cancel any pending proactive message since the user is active
      ProactiveMessagingService.cancelProactiveSchedule();

      // Get current messages and add user message immediately
      final messages = await _repository!.getMessages();
      state = state.copyWith(messages: messages);

      // Show typing indicator
      state = state.copyWith(isTyping: true);

      // Send to Groq and get response
      final response = await _repository!.sendMessageToYuki(text);

      // Reload messages with Yuki's response
      final updatedMessages = await _repository!.getMessages();
      state = state.copyWith(
        messages: updatedMessages,
        isTyping: false,
        error: null,
      );

      // Update relationship score in provider
      _ref.read(relationshipScoreProvider.notifier).refresh();

      // Sync mood from the engine back to the provider (in case it evolved)
      if (_repository != null) {
        _ref.read(personalityEngineProvider.notifier).syncFromEngine(_repository!.personalityEngine);
      }

      // Refresh reminders in case one was added
      _ref.read(reminderProvider.notifier).loadReminders();

      // Refresh memories in case any were extracted
      _ref.read(memoryListProvider.notifier).loadMemories();

      // Schedule next proactive message in the background
      ProactiveMessagingService.scheduleProactiveMessage(
        memoryRepository: _ref.read(memoryRepositoryProvider),
      );

    } catch (e) {
      state = state.copyWith(
        isTyping: false,
        error: e.toString(),
      );
      // Reload messages to show the user's message even if response failed
      try {
        final messages = await _repository!.getMessages();
        state = state.copyWith(messages: messages);
      } catch (_) {}
    }
  }

  Future<void> clearChat() async {
    await _ensureRepository();
    await _repository?.clearMessages();
    state = const ChatState();
  }

  void resetRepository() {
    _repository = null;
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});

// ========== Support Notifiers ==========

class PersonalityEngineNotifier extends StateNotifier<YukiMood> {
  final PersonalityEngine _engine = PersonalityEngine();

  PersonalityEngineNotifier() : super(YukiMood.caring) {
    // Load persisted mood on initialization
    _engine.loadPersistedMood();
    _engine.applyInteractionFrequencyInfluence();
    state = _engine.currentMood;
  }

  PersonalityEngine get engine => _engine;

  void setMood(YukiMood mood) {
    _engine.setMood(mood);
    state = mood;
  }

  void adjustFromMessage(String message) {
    _engine.adjustMoodFromMessage(message);
    state = _engine.currentMood;
  }

  /// Sync state from an external PersonalityEngine instance (e.g. after chat response)
  void syncFromEngine(PersonalityEngine engine) {
    state = engine.currentMood;
  }
}

class RelationshipScoreNotifier extends StateNotifier<RelationshipScore> {
  RelationshipScoreNotifier() : super(RelationshipScore.load());

  void updateScore(RelationshipScore score) {
    state = score;
  }

  void refresh() {
    state = RelationshipScore.load();
  }
}
