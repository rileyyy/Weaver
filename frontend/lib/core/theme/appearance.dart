import 'package:flutter/material.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';

/// How the app looks on this device: a colour scheme, and whether it's light,
/// dark or follows the system.
@immutable
class Appearance {
  const Appearance({
    this.scheme = ColourSchemeChoice.standard,
    this.mode = ThemeMode.system,
  });

  final ColourSchemeChoice scheme;
  final ThemeMode mode;

  Appearance copyWith({ColourSchemeChoice? scheme, ThemeMode? mode}) =>
      Appearance(scheme: scheme ?? this.scheme, mode: mode ?? this.mode);

  @override
  bool operator ==(Object other) =>
      other is Appearance && other.scheme == scheme && other.mode == mode;

  @override
  int get hashCode => Object.hash(scheme, mode);
}
