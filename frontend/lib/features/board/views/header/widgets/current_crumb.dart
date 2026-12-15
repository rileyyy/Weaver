import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';

/// The scope the board shows, as a title that, when there are lanes to
/// drill into, opens a menu of them.
class CurrentCrumb extends StatelessWidget {
  const CurrentCrumb({
    super.key,
    required this.crumb,
    required this.drillDownTargets,
    required this.onDrillDown,
  });

  final ScopeCrumb crumb;

  /// The swimlanes the scope shows, each of which can become the board's
  /// new top level.
  final List<ScopeCrumb> drillDownTargets;
  final Future<void> Function(ScopeCrumb target) onDrillDown;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      crumb.title,
      style: Theme.of(context).textTheme.titleLarge,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
    if (drillDownTargets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: title,
      );
    }

    return PopupMenuButton<ScopeCrumb>(
      tooltip: 'Drill down into a lane',
      onSelected: (target) => unawaited(onDrillDown(target)),
      itemBuilder: (_) => [
        for (final target in drillDownTargets)
          PopupMenuItem(value: target, child: Text(target.title)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: title),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
