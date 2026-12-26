import 'package:crm_mobile/features/followups/local_reminder_scheduler.dart';
import 'package:crm_mobile/features/followups/reminder_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reminder text hides phone numbers (TASK-05)', () {
    expect(
      maskPhoneNumbers('Call Ravi on +91 98765 43210 today'),
      'Call Ravi on [number hidden] today',
    );
    expect(
      buildFollowUpReminderBody(leadName: 'Ravi 9876543210', taskType: 'CALL'),
      'Follow-up due for Ravi [number hidden] (CALL)',
    );
    expect(
      buildVisitReminderBody(leadName: 'Ravi Kumar'),
      'Site visit with Ravi Kumar is coming up',
    );
  });

  test(
    'denied notification permission skips reminders without throwing',
    () async {
      final gateway = InMemoryNotificationGateway(permissionGranted: false);
      final scheduler = ReminderScheduler(gateway);

      final scheduled = await scheduler.scheduleReminder(
        LocalReminder(
          id: 'task-1',
          title: 'Follow-up due today',
          body: 'Follow-up due for Ravi Kumar (CALL)',
          scheduledAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );

      expect(scheduled, isFalse);
      expect(scheduler.permissionGranted, isFalse);
      expect(gateway.scheduled, isEmpty);
      expect(gateway.permissionRequests, 1);
    },
  );

  test(
    'reminders are restored after a reboot and past ones are skipped',
    () async {
      final gateway = InMemoryNotificationGateway();
      final scheduler = ReminderScheduler(gateway);
      final now = DateTime.utc(2026, 12, 25, 10);
      final stored = [
        LocalReminder(
          id: 'task-future',
          title: 'Follow-up due today',
          body: 'Follow-up due for Ravi 9876543210 (CALL)',
          scheduledAt: now.add(const Duration(hours: 2)),
        ),
        LocalReminder(
          id: 'task-past',
          title: 'Follow-up overdue',
          body: 'Follow-up overdue for Ravi Kumar (CALL)',
          scheduledAt: now.subtract(const Duration(hours: 2)),
        ),
      ];

      final restored = await scheduler.restoreAfterReboot(stored, now: now);

      expect(restored, 1);
      expect(gateway.scheduled.keys, ['task-future']);
      expect(
        gateway.scheduled['task-future']!.body,
        'Follow-up due for Ravi [number hidden] (CALL)',
      );
    },
  );
}
