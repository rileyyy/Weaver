import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/header/widgets/date_filter_button.dart';
import 'package:weaver/features/board/views/header/widgets/filter_section.dart';

class TimeFilterBar extends StatelessWidget {
  const TimeFilterBar({
    super.key,
    required this.start,
    required this.end,
    required this.onChanged,
    required this.onClear,
  });

  final DateTime? start;
  final DateTime? end;
  final void Function({DateTime? start, DateTime? end}) onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return FilterSection(
      title: 'Show items active',
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          DateFilterButton(
            label: 'from',
            value: start,
            lastDate: end,
            onPicked: (picked) => onChanged(start: picked, end: end),
            onCleared: () => onChanged(start: null, end: end),
          ),
          DateFilterButton(
            label: 'to',
            value: end,
            firstDate: start,
            onPicked: (picked) => onChanged(start: start, end: picked),
            onCleared: () => onChanged(start: start, end: null),
          ),
          if (start != null || end != null)
            TextButton(onPressed: onClear, child: const Text('Clear')),
        ],
      ),
    );
  }
}
