import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/reminder_model.dart';
import '../domain/reminder_repository.dart';

class ReminderNotifier extends StateNotifier<List<ReminderModel>> {
  final ReminderRepository _repository = ReminderRepository();

  ReminderNotifier() : super([]) {
    loadReminders();
  }

  Future<void> loadReminders() async {
    state = await _repository.getReminders();
  }

  Future<void> addReminder(String title, DateTime dateTime) async {
    await _repository.addReminder(title, dateTime);
    await loadReminders();
  }

  Future<void> toggleReminder(String id) async {
    await _repository.toggleReminder(id);
    await loadReminders();
  }

  Future<void> deleteReminder(String id) async {
    await _repository.deleteReminder(id);
    await loadReminders();
  }
}

final reminderProvider =
    StateNotifierProvider<ReminderNotifier, List<ReminderModel>>((ref) {
  return ReminderNotifier();
});
