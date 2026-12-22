import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_layout.dart';

/// A narrow draggable divider between two header cells. Only the header
/// carries resize handles — body rows read the same column widths, so
/// dragging a header divider resizes every row's cell in that column at
/// once.
class ResizeHandle extends StatelessWidget {
  static const double width = hierarchyResizeHandleWidth;

  const ResizeHandle({
    super.key,
    required this.onDrag,
    required this.onDragEnd,
  });

  final ValueChanged<double> onDrag;

  /// Called once the drag finishes or is cancelled, so the result can be
  /// saved once rather than on every move.
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragUpdate: (details) => onDrag(details.delta.dx),
        onHorizontalDragEnd: (_) => onDragEnd(),
        onHorizontalDragCancel: onDragEnd,
        child: SizedBox(
          width: width,
          child: Center(
            child: Container(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }
}
