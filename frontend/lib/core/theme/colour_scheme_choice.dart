import 'package:flutter/material.dart';

/// The colour schemes to choose from. Each is a seed that Material builds a
/// whole light and dark scheme from, so every screen follows it.
enum ColourSchemeChoice {
  indigo('Indigo', Colors.indigo),
  teal('Teal', Colors.teal),
  forest('Forest', Color(0xFF2E7D32)),
  sunset('Sunset', Colors.deepOrange),
  rose('Rose', Colors.pink),
  slate('Slate', Colors.blueGrey);

  const ColourSchemeChoice(this.label, this.seed);

  final String label;
  final Color seed;

  static const ColourSchemeChoice standard = indigo;

  /// The choice stored as [name], or the standard one for a name no longer
  /// offered.
  static ColourSchemeChoice named(String? name) => values.firstWhere(
    (choice) => choice.name == name,
    orElse: () => standard,
  );
}
