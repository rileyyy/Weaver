import 'package:flutter/material.dart';
import 'package:weaver/core/theme/appearance_view_model.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';

/// Picks the colour scheme and light or dark. Each choice applies at once,
/// so the app behind the dialog previews it.
Future<void> showAppearanceDialog(
  BuildContext context,
  AppearanceViewModel viewModel,
) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: const Text('Appearance'),
    scrollable: true,
    content: SizedBox(
      width: 360,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final appearance = viewModel.appearance;
          final textTheme = Theme.of(context).textTheme;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text('Colour scheme', style: textTheme.titleSmall),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final choice in ColourSchemeChoice.values)
                    ChoiceChip(
                      avatar: CircleAvatar(backgroundColor: choice.seed),
                      label: Text(choice.label),
                      selected: choice == appearance.scheme,
                      onSelected: (_) => viewModel.setScheme(choice),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text('Light or dark', style: textTheme.titleSmall),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {appearance.mode},
                onSelectionChanged: (modes) => viewModel.setMode(modes.single),
              ),
            ],
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: const Text('Done'),
      ),
    ],
  ),
);
