import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/hive_storage.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/services/groq_service.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../memory/domain/memory_repository.dart';
import '../data/models/message_model.dart';

class ProactiveMessagingService {
  static const _uuid = Uuid();
  static const int proactiveDelayMinutes = 15;

  /// Schedules a proactive message to be delivered after the delay
  static Future<void> scheduleProactiveMessage({
    required MemoryRepository memoryRepository,
  }) async {
    final apiKey = await SecureStorageService.getApiKey();
    if (apiKey == null || apiKey.isEmpty) return;

    final groqService = GroqService(apiKey: apiKey);
    
    // Clear any existing pending proactive messages and notifications
    await _clearPendingMessages();

    // Generate a spontaneous message using Groq
    try {
      final userProfile = await memoryRepository.getUserProfile();
      final nameStr = (userProfile.name?.isNotEmpty ?? false) ? "The user's name is ${userProfile.name}." : "The user is a friend.";
      
      final systemPrompt = '''
You are Yuki, a cute, sweet, and caring AI companion. 
$nameStr
The user hasn't talked to you in a while, and you are initiating a conversation.
Send a very short, natural, affectionate, or curious text message to check in on them, say you miss them, or ask about their day. 
Use emojis but keep it brief (1-2 sentences max). 
Do NOT act like an AI. Act like a real person texting their favorite person.
      '''.trim();

      final response = await groqService.sendMessage(messages: [
        GroqMessage(role: 'system', content: systemPrompt),
        GroqMessage(role: 'user', content: '(Initiate conversation)'),
      ]);

      if (response.isNotEmpty) {
        final scheduledTime = DateTime.now().add(const Duration(minutes: proactiveDelayMinutes));
        
        final proactiveMsg = MessageModel(
          id: _uuid.v4(),
          content: response,
          isUser: false,
          timestamp: scheduledTime,
          isNotification: true,
        );

        // Save to pending box
        await HiveStorage.put(
          AppConstants.proactiveBox,
          proactiveMsg.id,
          jsonEncode(proactiveMsg.toJson()),
        );

        // Schedule local notification
        await NotificationService.scheduleNotification(
          id: proactiveMsg.id.hashCode,
          title: 'Yuki 💕',
          body: response,
          scheduledDate: scheduledTime,
        );
      }
    } catch (e) {
      // Silently fail if groq generation fails
    }
  }

  /// Clears any pending proactive messages and cancels their notifications
  static Future<void> _clearPendingMessages() async {
    final pendingMessages = HiveStorage.getAll(AppConstants.proactiveBox);
    for (final value in pendingMessages) {
      try {
        final msg = MessageModel.fromJson(jsonDecode(value as String));
        await NotificationService.cancelNotification(msg.id.hashCode);
      } catch (_) {}
    }
    await HiveStorage.clearBox(AppConstants.proactiveBox);
  }

  /// Cancels the proactive schedule (e.g. when user sends a message)
  static Future<void> cancelProactiveSchedule() async {
    await _clearPendingMessages();
  }

  /// Moves past-due proactive messages from pending box to chat history
  static Future<void> syncProactiveMessages(Future<void> Function(MessageModel) saveMessage) async {
    final pendingValues = HiveStorage.getAll(AppConstants.proactiveBox);
    final now = DateTime.now();
    final toDelete = <String>[];

    for (final value in pendingValues) {
      try {
        final msg = MessageModel.fromJson(jsonDecode(value as String));
        if (msg.timestamp.isBefore(now)) {
          // It's time! Move it to chat.
          await saveMessage(msg);
          toDelete.add(msg.id);
        }
      } catch (_) {}
    }

    // Remove processed messages from the pending box
    for (final id in toDelete) {
      await HiveStorage.delete(AppConstants.proactiveBox, id);
    }
  }
}
