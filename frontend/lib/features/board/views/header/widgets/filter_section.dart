import 'package:flutter/material.dart';

/// One section of the Filters dialog: its title on a row of its own, with
/// the options below, so every section lines up the same however many
/// options it has.
class FilterSection extends StatelessWidget {
  const FilterSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        child,
      ],
    );
  }
}
