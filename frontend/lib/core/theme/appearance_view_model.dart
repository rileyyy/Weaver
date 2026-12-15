import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/core/presentation/view_model.dart';
import 'package:weaver/core/theme/appearance.dart';
import 'package:weaver/core/theme/appearance_store.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';

/// The app's look, shared by the whole app: changing it restyles every
/// screen at once and is remembered on the device.
@lazySingleton
class AppearanceViewModel extends ViewModel {
  AppearanceViewModel(this._store);

  final AppearanceStore _store;
  Appearance _appearance = const Appearance();

  Appearance get appearance => _appearance;

  Future<void> load() async {
    final stored = await _store.read();
    if (stored == _appearance) return;
    _appearance = stored;
    notifyIfActive();
  }

  void setScheme(ColourSchemeChoice scheme) =>
      _set(_appearance.copyWith(scheme: scheme));

  void setMode(ThemeMode mode) => _set(_appearance.copyWith(mode: mode));

  void _set(Appearance appearance) {
    if (appearance == _appearance) return;
    _appearance = appearance;
    notifyIfActive();
    unawaited(_store.write(appearance));
  }
}
