import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/notifications/notification_service.dart';
import '../data/models/reminder_model.dart';

class ReminderRepository {
  static const _uuid = Uuid();

  Box get _box => Hive.box(AppConstants.remindersBox);

  Future<List<ReminderModel>> getReminders() async {
    return _box.values.map((value) {
      return ReminderModel.fromJson(jsonDecode(value as String));
    }).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Future<void> addReminder(String title, DateTime dateTime) async {
    final reminder = ReminderModel(
      id: _uuid.v4(),
      title: title,
      dateTime: dateTime,
    );
    await _box.put(reminder.id, jsonEncode(reminder.toJson()));

    // Schedule notification
    await NotificationService.scheduleNotification(
      id: reminder.id.hashCode,
      title: 'Yuki Reminder 💕',
      body: title,
      scheduledDate: dateTime,
    );
  }

  Future<void> toggleReminder(String id) async {
    final data = _box.get(id);
    if (data == null) return;

    final reminder = ReminderModel.fromJson(jsonDecode(data as String));
    final updated = reminder.copyWith(isActive: !reminder.isActive);
    await _box.put(id, jsonEncode(updated.toJson()));

    if (!updated.isActive) {
      await NotificationService.cancelNotification(id.hashCode);
    }
  }

  Future<void> deleteReminder(String id) async {
    await _box.delete(id);
    await NotificationService.cancelNotification(id.hashCode);
  }

  Future<List<ReminderModel>> getUpcoming() async {
    final all = await getReminders();
    return all.where((r) => r.isActive && r.dateTime.isAfter(DateTime.now())).toList();
  }
}
