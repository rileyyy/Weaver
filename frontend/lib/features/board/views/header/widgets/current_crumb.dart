import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';

/// The scope the board shows: the trail's last crumb.
class CurrentCrumb extends StatelessWidget {
  const CurrentCrumb({super.key, required this.crumb});

  final ScopeCrumb crumb;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        crumb.title,
        style: Theme.of(context).textTheme.titleLarge,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }
}
