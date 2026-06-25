import '../data/models/message_model.dart';

abstract class ChatRepository {
  Future<List<MessageModel>> getMessages();
  Future<void> saveMessage(MessageModel message);
  Future<String> sendMessageToYuki(String userMessage);
  Future<void> clearMessages();
}
