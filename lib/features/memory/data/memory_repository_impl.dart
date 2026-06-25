import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';
import '../data/models/memory_model.dart';
import '../data/models/user_profile_model.dart';
import '../data/models/conversation_summary_model.dart';
import '../domain/memory_repository.dart';

class MemoryRepositoryImpl implements MemoryRepository {
  Box get _memoriesBox => Hive.box(AppConstants.memoriesBox);
  Box get _profileBox => Hive.box(AppConstants.userProfileBox);
  Box get _summariesBox => Hive.box(AppConstants.summariesBox);

  @override
  Future<void> saveMemory(MemoryModel memory) async {
    await _memoriesBox.put(memory.id, jsonEncode(memory.toJson()));
  }

  @override
  Future<List<MemoryModel>> getAllMemories() async {
    return _memoriesBox.values.map((value) {
      return MemoryModel.fromJson(jsonDecode(value as String));
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<MemoryModel>> getMemoriesByType(MemoryType type) async {
    final all = await getAllMemories();
    return all.where((m) => m.type == type).toList();
  }

  @override
  Future<void> deleteMemory(String id) async {
    await _memoriesBox.delete(id);
  }

  @override
  Future<void> clearAllMemories() async {
    await _memoriesBox.clear();
  }

  @override
  Future<void> saveUserProfile(UserProfileModel profile) async {
    await _profileBox.put('profile', jsonEncode(profile.toJson()));
  }

  @override
  Future<UserProfileModel> getUserProfile() async {
    final data = _profileBox.get('profile');
    if (data == null) return UserProfileModel.empty();
    return UserProfileModel.fromJson(jsonDecode(data as String));
  }

  @override
  Future<void> saveSummary(ConversationSummaryModel summary) async {
    await _summariesBox.put(summary.id, jsonEncode(summary.toJson()));
  }

  @override
  Future<List<ConversationSummaryModel>> getAllSummaries() async {
    return _summariesBox.values.map((value) {
      return ConversationSummaryModel.fromJson(jsonDecode(value as String));
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<MemoryModel>> searchMemories(String query) async {
    final all = await getAllMemories();
    final queryLower = query.toLowerCase();
    final queryWords = queryLower.split(RegExp(r'\s+')).where((w) => w.length > 2).toList();

    return all.where((memory) {
      final contentLower = memory.content.toLowerCase();
      final tagsLower = memory.tags.map((t) => t.toLowerCase()).toList();
      
      // Check if any query word matches content or tags
      return queryWords.any((word) =>
          contentLower.contains(word) ||
          tagsLower.any((tag) => tag.contains(word)));
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> exportAllData() async {
    final memories = await getAllMemories();
    final profile = await getUserProfile();
    final summaries = await getAllSummaries();

    return {
      'exportDate': DateTime.now().toIso8601String(),
      'profile': profile.toJson(),
      'memories': memories.map((m) => m.toJson()).toList(),
      'summaries': summaries.map((s) => s.toJson()).toList(),
    };
  }
}
