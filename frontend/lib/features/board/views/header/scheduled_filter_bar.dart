import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/header/widgets/filter_section.dart';

/// The Filters dialog's switch for the scheduled-or-in-progress rule: only items in a Doing
/// status or with dates (in the time frame, when one is set).
class ScheduledFilterBar extends StatelessWidget {
  const ScheduledFilterBar({
    super.key,
    required this.only,
    required this.onChanged,
  });

  final bool only;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterSection(
      title: 'Scope',
      child: FilterChip(
        label: const Text('Only in progress or scheduled'),
        tooltip: 'Items in a Doing status, or with dates',
        selected: only,
        onSelected: onChanged,
      ),
    );
  }
}
