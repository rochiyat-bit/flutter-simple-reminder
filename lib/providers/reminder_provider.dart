import 'package:flutter/foundation.dart';
import '../models/reminder.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class ReminderProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final NotificationService _notificationService = NotificationService();

  List<Reminder> _reminders = [];
  bool _isLoading = false;

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  bool get isLoading => _isLoading;

  // Get active (not completed) reminders
  List<Reminder> get activeReminders =>
      _reminders.where((r) => !r.isCompleted).toList();

  // Get completed reminders
  List<Reminder> get completedReminders =>
      _reminders.where((r) => r.isCompleted).toList();

  // Get today's reminders
  List<Reminder> get todayReminders =>
      _reminders.where((r) => r.isToday && !r.isCompleted).toList();

  // Get upcoming reminders (not today, not past)
  List<Reminder> get upcomingReminders => _reminders
      .where((r) =>
          !r.isToday && !r.isPast && !r.isCompleted)
      .toList();

  // Get past reminders
  List<Reminder> get pastReminders =>
      _reminders.where((r) => r.isPast && !r.isCompleted).toList();

  ReminderProvider() {
    _initialize();
  }

  // Initialize provider
  Future<void> _initialize() async {
    await _notificationService.initialize();
    await loadReminders();
  }

  // Load reminders from storage
  Future<void> loadReminders() async {
    _isLoading = true;
    notifyListeners();

    try {
      _reminders = await _storageService.loadReminders();
      // Sort by date
      _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    } catch (e) {
      print('Error loading reminders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new reminder
  Future<void> addReminder(Reminder reminder) async {
    try {
      _reminders.add(reminder);
      _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      await _storageService.saveReminders(_reminders);

      // Schedule notification
      await _notificationService.scheduleNotification(reminder);

      notifyListeners();
    } catch (e) {
      print('Error adding reminder: $e');
      rethrow;
    }
  }

  // Update an existing reminder
  Future<void> updateReminder(String id, Reminder updatedReminder) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        _reminders[index] = updatedReminder;
        _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
        await _storageService.saveReminders(_reminders);

        // Cancel old notification and schedule new one
        await _notificationService.cancelNotification(id);
        if (!updatedReminder.isCompleted) {
          await _notificationService.scheduleNotification(updatedReminder);
        }

        notifyListeners();
      }
    } catch (e) {
      print('Error updating reminder: $e');
      rethrow;
    }
  }

  // Delete a reminder
  Future<void> deleteReminder(String id) async {
    try {
      _reminders.removeWhere((r) => r.id == id);
      await _storageService.saveReminders(_reminders);

      // Cancel notification
      await _notificationService.cancelNotification(id);

      notifyListeners();
    } catch (e) {
      print('Error deleting reminder: $e');
      rethrow;
    }
  }

  // Toggle reminder completion
  Future<void> toggleCompletion(String id) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final reminder = _reminders[index];
        _reminders[index] = reminder.copyWith(
          isCompleted: !reminder.isCompleted,
        );
        await _storageService.saveReminders(_reminders);

        // Cancel notification if completed
        if (_reminders[index].isCompleted) {
          await _notificationService.cancelNotification(id);
        } else {
          await _notificationService.scheduleNotification(_reminders[index]);
        }

        notifyListeners();
      }
    } catch (e) {
      print('Error toggling reminder: $e');
      rethrow;
    }
  }

  // Clear all completed reminders
  Future<void> clearCompleted() async {
    try {
      _reminders.removeWhere((r) => r.isCompleted);
      await _storageService.saveReminders(_reminders);
      notifyListeners();
    } catch (e) {
      print('Error clearing completed reminders: $e');
      rethrow;
    }
  }

  // Get reminder by ID
  Reminder? getReminderById(String id) {
    try {
      return _reminders.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }
}
