import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/memory_model.dart';
import '../data/models/user_profile_model.dart';
import '../domain/memory_repository.dart';
import '../data/memory_repository_impl.dart';

final memoryRepoProvider = Provider<MemoryRepository>((ref) {
  return MemoryRepositoryImpl();
});

class MemoryListNotifier extends StateNotifier<List<MemoryModel>> {
  final MemoryRepository _repository;

  MemoryListNotifier(this._repository) : super([]) {
    loadMemories();
  }

  Future<void> loadMemories() async {
    state = await _repository.getAllMemories();
  }

  Future<void> deleteMemory(String id) async {
    await _repository.deleteMemory(id);
    await loadMemories();
  }

  Future<void> clearAll() async {
    await _repository.clearAllMemories();
    state = [];
  }

  Future<List<MemoryModel>> search(String query) async {
    return await _repository.searchMemories(query);
  }
}

final memoryListProvider =
    StateNotifierProvider<MemoryListNotifier, List<MemoryModel>>((ref) {
  return MemoryListNotifier(ref.read(memoryRepoProvider));
});

final userProfileProvider = FutureProvider<UserProfileModel>((ref) async {
  final repo = ref.read(memoryRepoProvider);
  return await repo.getUserProfile();
});

final memoryCountProvider = Provider<int>((ref) {
  return ref.watch(memoryListProvider).length;
});
