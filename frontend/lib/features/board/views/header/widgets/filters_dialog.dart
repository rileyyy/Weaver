import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/board_view_model.dart';
import 'package:weaver/features/board/views/header/done_filter_bar.dart';
import 'package:weaver/features/board/views/header/scheduled_filter_bar.dart';
import 'package:weaver/features/board/views/header/sort_bar.dart';
import 'package:weaver/features/board/views/header/space_filter_bar.dart';
import 'package:weaver/features/board/views/header/status_filter_bar.dart';
import 'package:weaver/features/board/views/header/tag_filter_bar.dart';
import 'package:weaver/features/board/views/header/widgets/time_filter_bar.dart';

/// The board's Filters dialog: every header filter, one section each,
/// scrolling when the screen is too short to show them all.
class FiltersDialog extends StatelessWidget {
  const FiltersDialog({super.key, required this.viewModel});

  final BoardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    // Desktop platforms, the web included, default to shrink-wrapped,
    // compact controls, so rows of wrapped chips touched while the
    // single-control sections kept their padding. One density on every
    // platform spaces every section alike.
    return Theme(
      data: Theme.of(context).copyWith(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
      ),
      child: AlertDialog(
        title: const Text('Filters'),
        scrollable: true,
        content: SizedBox(
          width: 360,
          child: ListenableBuilder(
            // Item edits don't notify the view model itself, but they can
            // add or drop a tag.
            listenable: Listenable.merge([viewModel, viewModel.itemChanges]),
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: _sections(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections() => [
    // Choosing among one Space means nothing.
    if (viewModel.spaces.length > 1)
      SpaceFilterBar(
        spaces: viewModel.spaces,
        selectedIds: viewModel.selectedSpaceIds,
        onChanged: (ids) => unawaited(viewModel.setSpaces(ids)),
      ),
    TimeFilterBar(
      start: viewModel.filterStart,
      end: viewModel.filterEnd,
      onChanged: viewModel.setTimeFilter,
      onClear: viewModel.clearTimeFilter,
    ),
    ScheduledFilterBar(
      only: viewModel.scheduledOrInProgressOnly,
      onChanged: viewModel.setScheduledOrInProgressOnly,
    ),
    StatusFilterBar(
      statuses: viewModel.statuses,
      hiddenStatusIds: viewModel.hiddenStatusIds,
      onToggle: viewModel.toggleStatusVisibility,
      spaceNameOf: viewModel.spansSpaces ? viewModel.spaceNameOfStatus : null,
      enabled: viewModel.spacesShareColumns,
    ),
    DoneFilterBar(
      showDone: viewModel.showDone,
      hidingDays: viewModel.currentSpace?.doneHidingDays,
      onChanged: viewModel.setShowDone,
    ),
    SortBar(value: viewModel.sortOption, onChanged: viewModel.setSortOption),
    if (viewModel.availableTags.isNotEmpty)
      TagFilterBar(
        availableTags: viewModel.availableTags,
        isSelected: viewModel.isTagFilterSelected,
        onToggle: viewModel.toggleTagFilter,
        tagMatch: viewModel.tagMatch,
        onTagMatchChanged: viewModel.setTagMatch,
      ),
  ];
}
