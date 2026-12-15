import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';

/// The "›" after the trail's last crumb: a menu of what's one level down,
/// under a heading that says what they are (Spaces or lanes).
class DrillDownButton extends StatelessWidget {
  const DrillDownButton({
    super.key,
    required this.heading,
    required this.targets,
    required this.onDrillDown,
  });

  final String heading;
  final List<ScopeCrumb> targets;
  final Future<void> Function(ScopeCrumb target) onDrillDown;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ScopeCrumb>(
      icon: const Icon(Icons.chevron_right),
      tooltip: heading,
      onSelected: (target) => unawaited(onDrillDown(target)),
      itemBuilder: (context) => [
        PopupMenuItem<ScopeCrumb>(
          enabled: false,
          height: 32,
          child: Text(heading, style: Theme.of(context).textTheme.labelLarge),
        ),
        for (final target in targets)
          PopupMenuItem(value: target, child: Text(target.title)),
      ],
    );
  }
}
