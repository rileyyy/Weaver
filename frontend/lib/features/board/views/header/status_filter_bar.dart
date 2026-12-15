import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/header/widgets/filter_section.dart';
import 'package:weaver/features/board/widgets/status_dot.dart';
import 'package:weaver/shared/models/work_item_status.dart';

class StatusFilterBar extends StatelessWidget {
  const StatusFilterBar({
    super.key,
    required this.statuses,
    required this.hiddenStatusIds,
    required this.onToggle,
    this.spaceNameOf,
    this.enabled = true,
  });

  final List<WorkItemStatus> statuses;
  final Set<String> hiddenStatusIds;
  final ValueChanged<String> onToggle;

  /// The Space a status belongs to, to tell apart same-named statuses
  /// while several Spaces are shown; null while one is.
  final String? Function(String statusId)? spaceNameOf;

  /// False while the shown Spaces have different columns, when hiding one
  /// Space's column would leave the sections unlike.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return FilterSection(
      title: 'Show columns',
      note: enabled ? null : 'Spaces shown have different columns',
      child: Wrap(
        spacing: 8,
        children: [
          for (final status in statuses)
            FilterChip(
              avatar: StatusDot(color: status.color),
              label: Text(switch (spaceNameOf?.call(status.id)) {
                final space? => '${status.name} ($space)',
                null => status.name,
              }),
              selected: !hiddenStatusIds.contains(status.id),
              onSelected: enabled ? (_) => onToggle(status.id) : null,
            ),
        ],
      ),
    );
  }
}
