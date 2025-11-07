import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder.dart';

class StorageService {
  static const String _reminderKey = 'reminders';

  // Save reminders to local storage
  Future<void> saveReminders(List<Reminder> reminders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> jsonList = reminders
          .map((reminder) => jsonEncode(reminder.toJson()))
          .toList();
      await prefs.setStringList(_reminderKey, jsonList);
    } catch (e) {
      print('Error saving reminders: $e');
      rethrow;
    }
  }

  // Load reminders from local storage
  Future<List<Reminder>> loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String>? jsonList = prefs.getStringList(_reminderKey);

      if (jsonList == null || jsonList.isEmpty) {
        return [];
      }

      return jsonList
          .map((jsonStr) => Reminder.fromJson(jsonDecode(jsonStr)))
          .toList();
    } catch (e) {
      print('Error loading reminders: $e');
      return [];
    }
  }

  // Clear all reminders
  Future<void> clearAllReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_reminderKey);
    } catch (e) {
      print('Error clearing reminders: $e');
      rethrow;
    }
  }
}
