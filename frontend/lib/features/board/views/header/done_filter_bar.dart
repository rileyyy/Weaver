import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/header/widgets/filter_section.dart';
import 'package:weaver/shared/formatting/day_count.dart';

/// The Filters dialog's switch for Done items the board hides once they
/// were completed longer ago than the Space's done-hiding period.
class DoneFilterBar extends StatelessWidget {
  const DoneFilterBar({
    super.key,
    required this.showDone,
    required this.hidingDays,
    required this.onChanged,
  });

  final bool showDone;

  /// The current Space's done-hiding period, to say what is hidden; null
  /// while no Space is shown.
  final int? hidingDays;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterSection(
      title: 'Done items',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FilterChip(
            label: const Text('Show done'),
            selected: showDone,
            onSelected: onChanged,
          ),
          if (!showDone && hidingDays != null)
            Text(
              _hiddenExplanation(hidingDays!),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  static String _hiddenExplanation(int days) =>
      'Hiding items completed more than '
      '${dayCount(days)} ago.';
}
