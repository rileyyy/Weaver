import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';
import 'package:weaver/features/board/views/header/widgets/current_crumb.dart';
import 'package:weaver/features/board/views/header/widgets/drill_down_button.dart';

class BreadcrumbBar extends StatelessWidget {
  const BreadcrumbBar({
    super.key,
    required this.breadcrumbs,
    required this.onSelect,
    required this.drillDownHeading,
    required this.drillDownTargets,
    required this.onDrillDown,
    this.leading,
  });

  final List<ScopeCrumb> breadcrumbs;
  final Future<void> Function(int index) onSelect;

  /// What's one level below the last crumb, offered by the "›" after it,
  /// and the heading naming them.
  final String drillDownHeading;
  final List<ScopeCrumb> drillDownTargets;
  final Future<void> Function(ScopeCrumb target) onDrillDown;

  /// Shown before the first crumb: the View menu, so the trail starts at
  /// the View it belongs to.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final lastIndex = breadcrumbs.length - 1;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ?leading,
        for (var i = 0; i < breadcrumbs.length; i++) ...[
          if (i > 0)
            Icon(
              Icons.chevron_right,
              size: 18,
              color: Theme.of(context).colorScheme.outline,
            ),
          if (i == lastIndex)
            CurrentCrumb(crumb: breadcrumbs[i])
          else
            TextButton(
              onPressed: () => unawaited(onSelect(i)),
              child: Text(breadcrumbs[i].title),
            ),
        ],
        if (drillDownTargets.isNotEmpty)
          DrillDownButton(
            heading: drillDownHeading,
            targets: drillDownTargets,
            onDrillDown: onDrillDown,
          ),
      ],
    );
  }
}
