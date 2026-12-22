import 'package:flutter/material.dart';
import 'package:weaver/core/dates/date_format.dart';
import 'package:weaver/features/admin/models/admin_audit_entry.dart';

/// One audit log entry: the action and its target, with when and by whom,
/// collapsed; the details once expanded, and ways to narrow the log to this
/// entry's admin or action.
class AdminAuditEntryTile extends StatelessWidget {
  const AdminAuditEntryTile({
    super.key,
    required this.entry,
    required this.onOnlyActor,
    required this.onOnlyAction,
  });

  final AdminAuditEntry entry;
  final VoidCallback onOnlyActor;
  final VoidCallback onOnlyAction;

  @override
  Widget build(BuildContext context) {
    final target = entry.targetLabel;
    return ExpansionTile(
      title: Text(
        target.isEmpty ? entry.actionLabel : '${entry.actionLabel}: $target',
      ),
      subtitle: Text(
        '${formatDate(entry.at)} ${formatTime(entry.at)} · '
        'by ${entry.actorUsername}',
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        if (entry.detailsText case final details?)
          SelectableText(
            details,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          )
        else
          const Text('No further details.'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: onOnlyActor,
              child: Text('Only ${entry.actorUsername}'),
            ),
            TextButton(
              onPressed: onOnlyAction,
              child: Text('Only “${entry.actionLabel}”'),
            ),
          ],
        ),
      ],
    );
  }
}
