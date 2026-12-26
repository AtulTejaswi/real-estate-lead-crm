import 'package:crm_mobile/features/followups/reminder_text.dart';

/// One on-device reminder (TASK-05). Stored locally so it can be scheduled again after a reboot.
class LocalReminder {
  const LocalReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime scheduledAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
  };

  factory LocalReminder.fromJson(Map<String, dynamic> json) {
    return LocalReminder(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      body: '${json['body'] ?? ''}',
      scheduledAt:
          DateTime.tryParse('${json['scheduledAt'] ?? ''}')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Platform boundary for local notifications. The production adapter wraps a local
/// notification plugin; tests use [InMemoryNotificationGateway].
abstract class LocalNotificationGateway {
  Future<bool> requestPermission();

  Future<void> schedule(LocalReminder reminder);

  Future<void> cancel(String id);
}

class InMemoryNotificationGateway implements LocalNotificationGateway {
  InMemoryNotificationGateway({this.permissionGranted = true});

  bool permissionGranted;
  int permissionRequests = 0;
  final Map<String, LocalReminder> scheduled = <String, LocalReminder>{};

  @override
  Future<bool> requestPermission() async {
    permissionRequests += 1;
    return permissionGranted;
  }

  @override
  Future<void> schedule(LocalReminder reminder) async {
    scheduled[reminder.id] = reminder;
  }

  @override
  Future<void> cancel(String id) async {
    scheduled.remove(id);
  }
}

/// Schedules follow-up and visit reminders locally. It asks for permission first, skips
/// scheduling when permission is denied (without throwing), masks phone numbers in the text,
/// and can restore stored reminders after a reboot.
class ReminderScheduler {
  ReminderScheduler(this.gateway);

  final LocalNotificationGateway gateway;
  bool permissionGranted = false;

  Future<bool> scheduleReminder(LocalReminder reminder) async {
    final granted = await gateway.requestPermission();
    permissionGranted = granted;
    if (!granted) return false;
    await gateway.schedule(
      LocalReminder(
        id: reminder.id,
        title: maskPhoneNumbers(reminder.title),
        body: maskPhoneNumbers(reminder.body),
        scheduledAt: reminder.scheduledAt,
      ),
    );
    return true;
  }

  /// Restores stored reminders after a reboot or app restart. Past reminders are skipped.
  Future<int> restoreAfterReboot(
    List<LocalReminder> stored, {
    DateTime? now,
  }) async {
    final granted = await gateway.requestPermission();
    permissionGranted = granted;
    if (!granted) return 0;
    final reference = now ?? DateTime.now();
    var restored = 0;
    for (final reminder in stored) {
      if (!reminder.scheduledAt.isAfter(reference)) continue;
      await gateway.schedule(
        LocalReminder(
          id: reminder.id,
          title: maskPhoneNumbers(reminder.title),
          body: maskPhoneNumbers(reminder.body),
          scheduledAt: reminder.scheduledAt,
        ),
      );
      restored += 1;
    }
    return restored;
  }
}
