import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

const Map<String, String> _statusWord = {
  'DONE': 'Completed',
  'CURRENT': 'Due today',
  'UPCOMING': 'Upcoming',
  'OVERDUE': 'Overdue',
  'RESCHEDULED': 'Rescheduled',
  'MISSED': 'Missed',
  'CANCELLED': 'Cancelled',
};

String _statusText(String? status) => _statusWord[status] ?? 'Upcoming';

/// Plain two-line timestamp in the device's local time. The status itself comes
/// from the server, so web and mobile always agree.
String _when(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return '';
  final local = parsed.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${local.day} ${months[local.month - 1]}, ${two(local.hour)}:${two(local.minute)}';
}

String _relativeFor(Map<String, dynamic> action) {
  final status = '${action['status'] ?? ''}';
  if (status == 'OVERDUE') {
    final days = action['overdueByDays'];
    if (days is num && days > 0) {
      return 'Overdue by ${days.toInt()} ${days == 1 ? 'day' : 'days'}';
    }
    return 'Overdue';
  }
  if (status == 'CURRENT') return 'Due today';
  return _when('${action['scheduledAt'] ?? ''}');
}

Color _statusColor(String? status) {
  switch (status) {
    case 'DONE':
      return DesignTokens.color_semantic_success_fg;
    case 'OVERDUE':
    case 'MISSED':
      return DesignTokens.color_semantic_danger_fg;
    case 'RESCHEDULED':
      return DesignTokens.color_semantic_warning_fg;
    case 'CURRENT':
      return DesignTokens.color_primary_700;
    default:
      return DesignTokens.color_text_secondary;
  }
}

IconData _stepIcon(String? status) {
  switch (status) {
    case 'DONE':
      return Icons.check_circle;
    case 'OVERDUE':
    case 'MISSED':
      return Icons.error;
    case 'RESCHEDULED':
      return Icons.event_repeat;
    case 'CURRENT':
      return Icons.radio_button_checked;
    default:
      return Icons.radio_button_unchecked;
  }
}

/// Schedule journey card for lead detail. It is driven only by real follow-up
/// and site-visit data returned by GET /leads/{id}/journey.
class LeadJourneyPanel extends StatelessWidget {
  const LeadJourneyPanel({super.key, required this.journey});

  final Map<String, dynamic>? journey;

  @override
  Widget build(BuildContext context) {
    final data = journey;
    final theme = Theme.of(context);
    if (data == null) {
      return const SizedBox.shrink();
    }
    final next = data['nextAction'];
    final tracker = data['tracker'];
    final upcoming = data['upcoming'] is List
        ? (data['upcoming'] as List).whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];
    final history = data['history'] is List
        ? (data['history'] as List).whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];
    final steps = tracker is Map<String, dynamic> && tracker['steps'] is List
        ? (tracker['steps'] as List).whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DesignTokens.color_surface_card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DesignTokens.color_surface_border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Next action', style: theme.textTheme.titleMedium),
              ),
              if (data['stage'] is Map<String, dynamic>)
                Text(
                  'Stage: ${(data['stage'] as Map<String, dynamic>)['name'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: DesignTokens.color_text_secondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (next is Map<String, dynamic>)
            Text(
              'Next: ${next['title'] ?? ''} - ${_relativeFor(next)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: next['status'] == 'OVERDUE'
                    ? DesignTokens.color_semantic_danger_fg
                    : DesignTokens.color_text_primary,
              ),
            )
          else
            const Text(
              'No next action. Schedule a follow-up or site visit so this lead does not go cold.',
            ),
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 14),
            if (tracker is Map<String, dynamic>)
              Text(
                '${tracker['title'] ?? ''} - ${_statusText('${tracker['status'] ?? ''}')}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 6),
            ...steps.map((step) {
              final status = '${step['status'] ?? 'UPCOMING'}';
              final word = _statusText(status);
              final when = _when(step['at'] as String?);
              final actor = step['actor'] is Map<String, dynamic>
                  ? '${(step['actor'] as Map<String, dynamic>)['name'] ?? ''}'
                  : '';
              final semantic =
                  '$word: ${step['label'] ?? ''}${when.isEmpty ? '' : ', $when'}${actor.isEmpty ? '' : ' by $actor'}';
              return Semantics(
                label: semantic,
                child: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _stepIcon(status),
                          size: 20,
                          color: _statusColor(status),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${step['label'] ?? ''}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    word,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _statusColor(status),
                                    ),
                                  ),
                                ],
                              ),
                              if (when.isNotEmpty)
                                Text(
                                  when,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DesignTokens.color_text_secondary,
                                  ),
                                ),
                              if (actor.isNotEmpty)
                                Text(
                                  actor,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DesignTokens.color_text_secondary,
                                  ),
                                ),
                              if (step['detail'] != null &&
                                  '${step['detail']}'.isNotEmpty)
                                Text(
                                  '${step['detail']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DesignTokens.color_text_secondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
          if (upcoming.length > 1) ...[
            const SizedBox(height: 10),
            Text('Scheduled actions', style: theme.textTheme.titleSmall),
            ...upcoming.map(
              (action) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text('${action['title'] ?? ''}')),
                    Text(
                      '${_when(action['scheduledAt'] as String?)} · ${_statusText('${action['status'] ?? ''}')}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DesignTokens.color_text_secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (history.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Recent schedule history', style: theme.textTheme.titleSmall),
            ...history.take(5).map((item) {
              final actor = item['actor'] is Map<String, dynamic>
                  ? ' · ${(item['actor'] as Map<String, dynamic>)['name'] ?? ''}'
                  : '';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item['title'] ?? ''}'),
                    Text(
                      '${_when(item['at'] as String?)}$actor',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DesignTokens.color_text_secondary,
                      ),
                    ),
                    if (item['event'] == 'RESCHEDULED' &&
                        item['previousAt'] != null)
                      Text(
                        'Was ${_when(item['previousAt'] as String?)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: DesignTokens.color_text_secondary,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
