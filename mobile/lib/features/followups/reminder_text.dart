/// Reminder text helpers (TASK-05). Notification text never shows phone numbers.
final RegExp _phonePattern = RegExp(r'\+?\d[\d\s\-().]{6,}\d');

/// Replaces phone-like digit runs with a neutral placeholder.
String maskPhoneNumbers(String text) {
  return text.replaceAll(_phonePattern, '[number hidden]');
}

String buildFollowUpReminderBody({
  required String leadName,
  required String taskType,
}) {
  return maskPhoneNumbers('Follow-up due for $leadName ($taskType)');
}

String buildVisitReminderBody({required String leadName}) {
  return maskPhoneNumbers('Site visit with $leadName is coming up');
}
