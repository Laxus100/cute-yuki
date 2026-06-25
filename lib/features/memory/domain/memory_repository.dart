import '../data/models/memory_model.dart';
import '../data/models/user_profile_model.dart';
import '../data/models/conversation_summary_model.dart';

abstract class MemoryRepository {
  // Memory CRUD
  Future<void> saveMemory(MemoryModel memory);
  Future<List<MemoryModel>> getAllMemories();
  Future<List<MemoryModel>> getMemoriesByType(MemoryType type);
  Future<void> deleteMemory(String id);
  Future<void> clearAllMemories();

  // User Profile
  Future<void> saveUserProfile(UserProfileModel profile);
  Future<UserProfileModel> getUserProfile();

  // Conversation Summaries
  Future<void> saveSummary(ConversationSummaryModel summary);
  Future<List<ConversationSummaryModel>> getAllSummaries();

  // Search
  Future<List<MemoryModel>> searchMemories(String query);

  // Export
  Future<Map<String, dynamic>> exportAllData();
}
