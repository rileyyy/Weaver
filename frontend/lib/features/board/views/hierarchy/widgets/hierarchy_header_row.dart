import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_layout.dart';
import 'package:weaver/features/board/views/hierarchy/widgets/header_cell.dart';
import 'package:weaver/features/board/views/hierarchy/widgets/resize_handle.dart';

class HierarchyHeaderRow extends StatelessWidget {
  const HierarchyHeaderRow({
    super.key,
    required this.columns,
    required this.columnWidths,
    required this.onResize,
    required this.onResizeEnd,
  });

  final List<HierarchyColumn> columns;
  final HierarchyColumnWidths columnWidths;
  final void Function(HierarchyColumn column, double deltaX) onResize;
  final VoidCallback onResizeEnd;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: hierarchyRowHorizontalPadding,
      ),
      // The handles have no height of their own; without stretching to the
      // labels' height they'd be zero tall, so neither seen nor draggable.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final column in columns) ...[
              HeaderCell(
                label: column.headerLabel,
                width: columnWidths[column],
                style: style,
              ),
              ResizeHandle(
                onDrag: (dx) => onResize(column, dx),
                onDragEnd: onResizeEnd,
              ),
            ],
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}
