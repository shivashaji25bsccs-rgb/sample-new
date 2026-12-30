import 'dart:convert';
import 'dart:io';
import '../models/reminder_model.dart';

/// Persists PawCover reminders locally as JSON.
class ReminderStorageService {
  const ReminderStorageService();

  File get _file => File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}pawcover_reminders.json');

  Future<List<ReminderModel>> loadReminders() async {
    try {
      if (!await _file.exists()) return [];
      final raw = await _file.readAsString();
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ReminderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReminders(List<ReminderModel> reminders) async {
    try {
      await _file.writeAsString(
        jsonEncode(reminders.map((r) => r.toJson()).toList()),
      );
    } catch (_) {
      // Ignore storage errors so UI remains responsive.
    }
  }

  Future<List<ReminderModel>> upsertReminder(ReminderModel reminder) async {
    final list = await loadReminders();
    final idx = list.indexWhere((r) => r.id == reminder.id);
    if (idx >= 0) {
      list[idx] = reminder;
    } else {
      list.add(reminder);
    }
    await saveReminders(list);
    return list;
  }

  Future<List<ReminderModel>> deleteReminder(String id) async {
    final list = await loadReminders();
    list.removeWhere((r) => r.id == id);
    await saveReminders(list);
    return list;
  }
}
