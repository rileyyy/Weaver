import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/theme/app_theme.dart';
import 'package:weaver/core/theme/appearance_dialog.dart';
import 'package:weaver/core/theme/appearance_view_model.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';

import 'fakes/in_memory_appearance_store.dart';

void main() {
  Future<AppearanceViewModel> open(WidgetTester tester) async {
    final viewModel = AppearanceViewModel(InMemoryAppearanceStore());
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light(viewModel.appearance.scheme),
          darkTheme: AppTheme.dark(viewModel.appearance.scheme),
          themeMode: viewModel.appearance.mode,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppearanceDialog(context, viewModel),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return viewModel;
  }

  testWidgets('offers every scheme, with the current one selected', (
    tester,
  ) async {
    await open(tester);

    for (final choice in ColourSchemeChoice.values) {
      expect(find.widgetWithText(ChoiceChip, choice.label), findsOneWidget);
    }
    final selected = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Indigo'),
    );
    expect(selected.selected, isTrue);
  });

  testWidgets('picking a scheme restyles the app behind the dialog', (
    tester,
  ) async {
    final viewModel = await open(tester);
    final before = Theme.of(tester.element(find.text('open'))).colorScheme;

    await tester.tap(find.text('Sunset'));
    await tester.pumpAndSettle();

    expect(viewModel.appearance.scheme, ColourSchemeChoice.sunset);
    final after = Theme.of(tester.element(find.text('open'))).colorScheme;
    expect(after.primary, isNot(before.primary));
  });

  testWidgets('dark switches the app to its dark theme', (tester) async {
    await open(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('open'))).brightness,
      Brightness.dark,
    );
  });
}
