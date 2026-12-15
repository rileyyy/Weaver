import 'package:flutter/material.dart';

/// One section of the Filters dialog: its title on a row of its own, with
/// the options below, so every section lines up the same however many
/// options it has.
class FilterSection extends StatelessWidget {
  const FilterSection({
    super.key,
    required this.title,
    this.note,
    required this.child,
  });

  final String title;

  /// A line under the title, e.g. to say why the options can't be used.
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(title, style: textTheme.titleSmall),
        if (note case final note?) Text(note, style: textTheme.bodySmall),
        child,
      ],
    );
  }
}
