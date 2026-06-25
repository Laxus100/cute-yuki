import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

class HiveStorage {
  static Future<void> initialize() async {
    await Hive.initFlutter();
  }

  static Future<Box<dynamic>> openBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box(name);
    }
    return await Hive.openBox(name);
  }

  static Future<void> openAllBoxes() async {
    await Future.wait([
      openBox(AppConstants.messagesBox),
      openBox(AppConstants.memoriesBox),
      openBox(AppConstants.userProfileBox),
      openBox(AppConstants.remindersBox),
      openBox(AppConstants.summariesBox),
      openBox(AppConstants.settingsBox),
      openBox(AppConstants.relationshipBox),
      openBox(AppConstants.recipesBox),
      openBox(AppConstants.proactiveBox),
    ]);
  }

  // Generic CRUD operations
  static Future<void> put(String boxName, String key, dynamic value) async {
    final box = await openBox(boxName);
    await box.put(key, value);
  }

  static dynamic get(String boxName, String key, {dynamic defaultValue}) {
    final box = Hive.box(boxName);
    return box.get(key, defaultValue: defaultValue);
  }

  static Future<void> delete(String boxName, String key) async {
    final box = await openBox(boxName);
    await box.delete(key);
  }

  static List<dynamic> getAll(String boxName) {
    final box = Hive.box(boxName);
    return box.values.toList();
  }

  static Future<void> putAt(String boxName, int index, dynamic value) async {
    final box = await openBox(boxName);
    await box.putAt(index, value);
  }

  static Future<void> add(String boxName, dynamic value) async {
    final box = await openBox(boxName);
    await box.add(value);
  }

  static Future<void> clearBox(String boxName) async {
    final box = await openBox(boxName);
    await box.clear();
  }

  static Future<void> clearAllData() async {
    await Future.wait([
      clearBox(AppConstants.messagesBox),
      clearBox(AppConstants.memoriesBox),
      clearBox(AppConstants.userProfileBox),
      clearBox(AppConstants.remindersBox),
      clearBox(AppConstants.summariesBox),
      clearBox(AppConstants.settingsBox),
      clearBox(AppConstants.relationshipBox),
      clearBox(AppConstants.recipesBox),
      clearBox(AppConstants.proactiveBox),
    ]);
  }

  static int getBoxLength(String boxName) {
    final box = Hive.box(boxName);
    return box.length;
  }

  /// Get total storage usage in bytes (approximate)
  static Future<int> getTotalStorageSize() async {
    int totalSize = 0;
    final boxNames = [
      AppConstants.messagesBox,
      AppConstants.memoriesBox,
      AppConstants.userProfileBox,
      AppConstants.remindersBox,
      AppConstants.summariesBox,
      AppConstants.settingsBox,
      AppConstants.relationshipBox,
      AppConstants.recipesBox,
      AppConstants.proactiveBox,
    ];
    for (final name in boxNames) {
      final box = Hive.box(name);
      // Rough estimate: serialize all values
      for (final value in box.values) {
        totalSize += value.toString().length * 2; // UTF-16 estimate
      }
    }
    return totalSize;
  }
}
