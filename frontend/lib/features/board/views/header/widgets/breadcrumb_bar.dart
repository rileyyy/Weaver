import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';
import 'package:weaver/features/board/views/header/widgets/current_crumb.dart';

class BreadcrumbBar extends StatelessWidget {
  const BreadcrumbBar({
    super.key,
    required this.breadcrumbs,
    required this.onSelect,
    required this.drillDownTargets,
    required this.onDrillDown,
  });

  final List<ScopeCrumb> breadcrumbs;
  final Future<void> Function(int index) onSelect;

  /// What the current (last) crumb offers to drill into: the swimlanes it
  /// shows, each of which can become the board's new top level.
  final List<ScopeCrumb> drillDownTargets;
  final Future<void> Function(ScopeCrumb target) onDrillDown;

  @override
  Widget build(BuildContext context) {
    final lastIndex = breadcrumbs.length - 1;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < breadcrumbs.length; i++) ...[
          if (i > 0)
            Icon(
              Icons.chevron_right,
              size: 18,
              color: Theme.of(context).colorScheme.outline,
            ),
          if (i == lastIndex)
            CurrentCrumb(
              crumb: breadcrumbs[i],
              drillDownTargets: drillDownTargets,
              onDrillDown: onDrillDown,
            )
          else
            TextButton(
              onPressed: () => unawaited(onSelect(i)),
              child: Text(breadcrumbs[i].title),
            ),
        ],
      ],
    );
  }
}
