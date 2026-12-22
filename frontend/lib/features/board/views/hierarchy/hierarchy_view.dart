import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/board_view_model.dart';
import 'package:weaver/features/board/models/flattened_tree_row.dart';
import 'package:weaver/features/board/models/space_header_row.dart';
import 'package:weaver/features/board/state/flatten_tree.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths_view_model.dart';
import 'package:weaver/features/board/views/hierarchy/widgets/hierarchy_header_row.dart';
import 'package:weaver/features/board/views/hierarchy/widgets/hierarchy_item_tile.dart';
import 'package:weaver/features/board/widgets/space_section_header.dart';
import 'package:weaver/shared/models/space.dart';
import 'package:weaver/shared/widgets/load_error_view.dart';

/// Every work item nested under its parent, respecting the same time/search/
/// status filters and sort order as the swim-lane board (see
/// [BoardViewModel.hierarchyRoots]). Loaded lazily by the board view the
/// first time this tab is opened. While several Spaces show, each Space's
/// trees sit under a heading naming it.
///
/// Columns, left to right: a work-item-number column, a title column (whose
/// expand/collapse caret and text indent together by depth, as in a file
/// tree), then Status, Assigned To, Tags and, when the Space has a field
/// that rolls up, Totals — every column independently resizable by dragging
/// the header dividers. Column widths are remembered on the device (see
/// [HierarchyColumnWidthsViewModel]); the collapse set below is view state
/// only. When the columns are wider than the screen, header and rows scroll
/// horizontally together.
class HierarchyView extends StatefulWidget {
  const HierarchyView({
    super.key,
    required this.viewModel,
    required this.columnWidths,
    required this.onItemOpened,
    required this.onAssignRequested,
    required this.onAddTagsRequested,
    required this.onSpaceTapped,
  });

  final BoardViewModel viewModel;
  final HierarchyColumnWidthsViewModel columnWidths;
  final void Function(Space space) onSpaceTapped;
  final void Function(String workItemId) onItemOpened;
  final void Function(String workItemId, String? currentAssigneeId)
  onAssignRequested;
  final void Function(String workItemId, List<String> currentTags)
  onAddTagsRequested;

  @override
  State<HierarchyView> createState() => _HierarchyViewState();
}

class _HierarchyViewState extends State<HierarchyView> {
  final Set<String> _collapsedIds = {};

  @override
  void initState() {
    super.initState();
    // Read once per run, usually while the hierarchy itself is still
    // loading, so the stored widths are in place by the first table frame.
    unawaited(widget.columnWidths.load());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.columnWidths,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final viewModel = widget.viewModel;
    final columnWidths = widget.columnWidths.widths;

    if (viewModel.isHierarchyLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = viewModel.hierarchyLoadError;
    if (error != null) {
      return LoadErrorView(message: error, onRetry: viewModel.loadHierarchy);
    }

    final rows = viewModel.spansSpaces
        ? flattenSections(
            viewModel.hierarchySections,
            collapsedIds: _collapsedIds,
          )
        : flattenTree(viewModel.hierarchyRoots, collapsedIds: _collapsedIds);
    final columns = HierarchyColumn.shown(
      withTotals: !viewModel.hierarchyRollUps.isEmpty,
    );
    final rowWidth = columnWidths.rowWidthOf(columns);

    final table = Column(
      children: [
        HierarchyHeaderRow(
          columns: columns,
          columnWidths: columnWidths,
          onResize: widget.columnWidths.resize,
          onResizeEnd: widget.columnWidths.saveResize,
        ),
        Expanded(
          child: rows.isEmpty
              ? const Center(
                  child: Text('No work items match the current filters.'),
                )
              : ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    if (row is SpaceHeaderRow) {
                      return SpaceSectionHeader(
                        space: row.space,
                        onTap: () => widget.onSpaceTapped(row.space),
                      );
                    }
                    final node = (row as FlattenedTreeRow).node;
                    return HierarchyItemTile(
                      node: node,
                      depth: row.depth,
                      columns: columns,
                      columnWidths: columnWidths,
                      isCollapsed: _collapsedIds.contains(node.item.id),
                      onToggleCollapsed: () => setState(() {
                        if (!_collapsedIds.remove(node.item.id)) {
                          _collapsedIds.add(node.item.id);
                        }
                      }),
                      onTap: () => widget.onItemOpened(node.item.id),
                      onAssignTapped: () => widget.onAssignRequested(
                        node.item.id,
                        node.item.assignedToUserId,
                      ),
                      onAddTagTapped: () => widget.onAddTagsRequested(
                        node.item.id,
                        node.item.tags,
                      ),
                      viewModel: viewModel,
                    );
                  },
                ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > rowWidth
            ? constraints.maxWidth
            : rowWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: width, child: table),
        );
      },
    );
  }
}
