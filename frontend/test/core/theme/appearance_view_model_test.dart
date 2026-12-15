import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/theme/appearance.dart';
import 'package:weaver/core/theme/appearance_view_model.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';

import 'fakes/in_memory_appearance_store.dart';

void main() {
  test('starts with the standard look until the stored one loads', () async {
    final store = InMemoryAppearanceStore(
      const Appearance(scheme: ColourSchemeChoice.teal, mode: ThemeMode.dark),
    );
    final viewModel = AppearanceViewModel(store);
    expect(viewModel.appearance, const Appearance());

    var notified = 0;
    viewModel.addListener(() => notified++);
    await viewModel.load();

    expect(viewModel.appearance.scheme, ColourSchemeChoice.teal);
    expect(viewModel.appearance.mode, ThemeMode.dark);
    expect(notified, 1);
  });

  test('a choice applies at once and is remembered', () async {
    final store = InMemoryAppearanceStore();
    var notified = 0;
    final viewModel = AppearanceViewModel(store)
      ..addListener(() => notified++)
      ..setScheme(ColourSchemeChoice.rose)
      ..setMode(ThemeMode.light);
    await pumpEventQueue();

    expect(viewModel.appearance.scheme, ColourSchemeChoice.rose);
    expect(store.stored, viewModel.appearance);
    expect(notified, 2);
  });

  test('choosing what is already chosen changes nothing', () async {
    final store = InMemoryAppearanceStore();
    AppearanceViewModel(store).setScheme(ColourSchemeChoice.standard);
    await pumpEventQueue();

    expect(store.writes, 0);
  });

  test('a stored scheme no longer offered reads as the standard one', () {
    expect(ColourSchemeChoice.named('magenta'), ColourSchemeChoice.standard);
    expect(ColourSchemeChoice.named(null), ColourSchemeChoice.standard);
    expect(ColourSchemeChoice.named('forest'), ColourSchemeChoice.forest);
  });
}
