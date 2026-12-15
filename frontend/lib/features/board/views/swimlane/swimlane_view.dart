import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/swimlane.dart';
import 'package:weaver/features/board/models/work_item_card.dart';
import 'package:weaver/features/board/views/swimlane/swimlane_layout.dart';
import 'package:weaver/features/board/views/swimlane/widgets/grid_row_box.dart';
import 'package:weaver/features/board/views/swimlane/widgets/status_column.dart';
import 'package:weaver/features/board/views/swimlane/widgets/swimlane_label.dart';
import 'package:weaver/features/board/widgets/assignee_avatar.dart';
import 'package:weaver/shared/models/work_item_status.dart';

/// The swimlane board itself: a pinned lane-label column on the left plus
/// a columns area on the right. When [width] is wide enough to give every
/// status column at least [minColumnWidth] alongside the label column,
/// the columns stretch evenly to fill the remaining width and nothing
/// scrolls horizontally. Otherwise each column keeps [minColumnWidth] and
/// only the columns area scrolls horizontally — the label column, being a
/// sibling outside that scroll view, stays in view.
///
/// Each lane's label and row listen to that lane alone, so a change to one
/// card rebuilds its own lane and leaves the others be.
class SwimlaneView extends StatelessWidget {
  const SwimlaneView({
    super.key,
    required this.width,
    required this.statuses,
    required this.swimlaneListenables,
    required this.onCardDropped,
    required this.onCardCreated,
    required this.onCardReparented,
    required this.onCardDetailsOpened,
    required this.onSwimlaneLabelTapped,
    required this.onAssignRequested,
    required this.onAddTagsRequested,
    required this.cardVisible,
    required this.cardComparator,
    required this.assigneeInitialFor,
    required this.typeColorFor,
    required this.collapsedSwimlaneIds,
    required this.onToggleSwimlaneCollapsed,
    required this.onToggleAllSwimlanesCollapsed,
  });

  final double width;
  final List<WorkItemStatus> statuses;
  final List<ValueListenable<Swimlane>> swimlaneListenables;
  final CardDropCallback onCardDropped;
  final CardCreateCallback onCardCreated;
  final Future<void> Function(WorkItemCard card, String newParentId)
  onCardReparented;
  final void Function(WorkItemCard card) onCardDetailsOpened;
  final void Function(String workItemId) onSwimlaneLabelTapped;
  final void Function(String workItemId, String? currentAssigneeId)
  onAssignRequested;
  final void Function(String workItemId, List<String> currentTags)
  onAddTagsRequested;
  final bool Function(WorkItemCard card) cardVisible;
  final Comparator<WorkItemCard>? cardComparator;
  final String? Function(String? userId) assigneeInitialFor;
  final Color? Function(String? typeId) typeColorFor;
  final Set<String> collapsedSwimlaneIds;
  final void Function(String parentId) onToggleSwimlaneCollapsed;
  final VoidCallback onToggleAllSwimlanesCollapsed;

  @override
  Widget build(BuildContext context) {
    final labelWidth = laneLabelWidthFor(width);
    final availableForColumns = width - labelWidth;
    final useFlexColumns =
        statuses.isNotEmpty &&
        availableForColumns >= statuses.length * minColumnWidth;
    final columnOuterWidth = useFlexColumns
        ? availableForColumns / statuses.length
        : minColumnWidth;
    final cardWidth =
        (columnOuterWidth - statusColumnChrome - cardGridSpacing) / 2;
    // Half of cardWidth (cards are short and squat so each shows more),
    // but never less than the card's content needs: cards have an exact
    // height so these lane heights always match what renders.
    final minCardHeight = _minCardHeight(context);
    final cardHeight = cardWidth * 0.5 > minCardHeight
        ? cardWidth * 0.5
        : minCardHeight;

    final baseHeaderStyle = Theme.of(context).textTheme.titleMedium;
    final headerTextStyle = baseHeaderStyle?.copyWith(
      fontSize: (baseHeaderStyle.fontSize ?? 16) * gridHeaderFontScale,
      color: onGridBackground,
      fontWeight: FontWeight.w600,
    );

    // A lane's id never changes, so reading it here without listening is
    // safe; everything else about a lane is read inside its own builder.
    final allSwimlanesCollapsed =
        swimlaneListenables.isNotEmpty &&
        swimlaneListenables.every(
          (lane) => collapsedSwimlaneIds.contains(lane.value.parentId),
        );

    final labelColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridRowBox(
          height: headerRowHeight,
          showBottomBorder: true,
          child: Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              iconSize: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(
                width: headerRowHeight,
                height: headerRowHeight,
              ),
              color: onGridBackground,
              icon: Icon(
                allSwimlanesCollapsed ? Icons.unfold_more : Icons.unfold_less,
              ),
              tooltip: allSwimlanesCollapsed ? 'Expand all' : 'Collapse all',
              onPressed: onToggleAllSwimlanesCollapsed,
            ),
          ),
        ),
        for (final listenable in swimlaneListenables)
          ValueListenableBuilder(
            valueListenable: listenable,
            builder: (context, lane, _) => GridRowBox(
              height: _rowHeightFor(context, lane, cardHeight),
              showBottomBorder: true,
              child: SwimlaneLabel(
                swimlane: lane,
                assigneeInitial: assigneeInitialFor(lane.assignedToUserId),
                isCollapsed: collapsedSwimlaneIds.contains(lane.parentId),
                onCardReparented: onCardReparented,
                onTapped: onSwimlaneLabelTapped,
                onAssignTapped: () =>
                    onAssignRequested(lane.parentId, lane.assignedToUserId),
                onToggleCollapsed: () =>
                    onToggleSwimlaneCollapsed(lane.parentId),
              ),
            ),
          ),
      ],
    );

    final headerRow = GridRowBox(
      height: headerRowHeight,
      showBottomBorder: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final status in statuses)
            _columnWrapper(
              flex: useFlexColumns,
              showRightBorder: status != statuses.last,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(status.name, style: headerTextStyle),
                ),
              ),
            ),
        ],
      ),
    );

    // The label and the row each measure the lane's height rather than
    // share it, so that neither has to rebuild for the other's lane.
    final laneRows = [
      for (final listenable in swimlaneListenables)
        ValueListenableBuilder(
          valueListenable: listenable,
          builder: (context, lane, _) => GridRowBox(
            height: _rowHeightFor(context, lane, cardHeight),
            showBottomBorder: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final status in statuses)
                  _columnWrapper(
                    flex: useFlexColumns,
                    showRightBorder: status != statuses.last,
                    child: StatusColumn(
                      swimlane: lane,
                      status: status,
                      cardWidth: cardWidth,
                      cardHeight: cardHeight,
                      isCollapsed: collapsedSwimlaneIds.contains(lane.parentId),
                      onCardDropped: onCardDropped,
                      onCardCreated: onCardCreated,
                      onCardDetailsOpened: onCardDetailsOpened,
                      onAssignRequested: onAssignRequested,
                      onAddTagsRequested: onAddTagsRequested,
                      cardVisible: cardVisible,
                      cardComparator: cardComparator,
                      assigneeInitialFor: assigneeInitialFor,
                      typeColorFor: typeColorFor,
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];

    final columnsContent = Column(children: [headerRow, ...laneRows]);
    final columnsArea = useFlexColumns
        ? columnsContent
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: statuses.length * minColumnWidth,
              child: columnsContent,
            ),
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The line separating lane titles from the status columns. Drawn
        // over the label column's edge rather than beside it, so it takes
        // no width from either side.
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: const BoxDecoration(
            border: Border(right: BorderSide(color: gridLineColor)),
          ),
          child: SizedBox(width: labelWidth, child: labelColumn),
        ),
        Expanded(child: columnsArea),
      ],
    );
  }

  /// A collapsed lane gets the taller of [collapsedSwimlaneRowHeight] (room
  /// enough for a collapsed status cell's card-count text) or its label's
  /// own wrapped-title height (see [_swimlaneLabelMinHeight]) — a collapsed
  /// label still soft-wraps rather than eliding, so a long title can still
  /// need more than one line even while collapsed.
  ///
  /// An expanded lane gets the taller of: enough rows of [cardHeight] cards
  /// for the busiest status column in this lane (plus always at least one
  /// trailing empty slot, so a full grid never looks completely "closed" —
  /// dropping one more card always has visible room to land in; defaulting
  /// to a single row of two slots when the lane is empty, rather than
  /// reserving a taller 2x2 grid up front), or whatever the lane's own label
  /// needs to fit its (possibly wrapped) title and assignee avatar.
  double _rowHeightFor(BuildContext context, Swimlane lane, double cardHeight) {
    if (collapsedSwimlaneIds.contains(lane.parentId)) {
      final labelHeight = _swimlaneLabelMinHeight(
        context,
        lane,
        showsAvatar: false,
      );
      return labelHeight > collapsedSwimlaneRowHeight
          ? labelHeight
          : collapsedSwimlaneRowHeight;
    }

    var maxCount = 0;
    for (final status in statuses) {
      final count = lane.cards
          .where((c) => c.statusId == status.id && cardVisible(c))
          .length;
      if (count > maxCount) maxCount = count;
    }

    final rows = ((maxCount + 1) / 2).ceil();
    final cardBasedHeight =
        rows * cardHeight + (rows - 1) * cardGridSpacing + statusColumnChrome;
    final labelHeight = _swimlaneLabelMinHeight(
      context,
      lane,
      showsAvatar: true,
    );
    return cardBasedHeight > labelHeight ? cardBasedHeight : labelHeight;
  }

  /// The [SwimlaneLabel]'s own minimum height: its top/bottom padding, plus
  /// its (possibly multi-line, wrapped) title, plus — when [showsAvatar] —
  /// the fixed gap and assignee avatar below it. Measured directly rather
  /// than guessed, since the label and the status-columns row it sits
  /// beside must always end up exactly the same height (see [GridRowBox]).
  double _swimlaneLabelMinHeight(
    BuildContext context,
    Swimlane lane, {
    required bool showsAvatar,
  }) {
    final baseLabelStyle = Theme.of(context).textTheme.titleSmall;
    final labelStyle = baseLabelStyle?.copyWith(
      fontSize: (baseLabelStyle.fontSize ?? 14) * gridHeaderFontScale,
    );
    final textPainter = TextPainter(
      text: TextSpan(text: lane.title, style: labelStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: laneLabelWidthFor(width) - swimlaneLabelChrome);
    final textHeight = textPainter.height;
    textPainter.dispose();

    const topPadding = 16;
    const bottomPadding = 8;
    const gapBeforeAvatar = 24;
    // A small cushion on top of the measured text height — TextPainter's
    // layout outside the widget tree can land a pixel or so short of what
    // the actual Text widget renders (rounding, font metrics), and this is
    // a floor other content must never clip against.
    const measurementSafetyMargin = 4;
    var height =
        topPadding + textHeight + measurementSafetyMargin + bottomPadding;
    if (showsAvatar) height += gapBeforeAvatar + AssigneeAvatar.cardSize;
    return height;
  }

  /// What a card's content needs: its padding, two
  /// title lines, one schedule line, a gap and the avatar row (see
  /// `BoardCard`). Measured with the current text scale rather than guessed.
  double _minCardHeight(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final baseTitle = textTheme.bodyMedium;
    final titleStyle = baseTitle?.copyWith(
      fontSize: (baseTitle.fontSize ?? 14) + 2,
    );
    double lineHeight(TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: 'Ag', style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    const cardPadding = 16;
    const gapBeforeAvatarRow = 4;
    return cardPadding +
        2 * lineHeight(titleStyle) +
        lineHeight(textTheme.bodySmall) +
        gapBeforeAvatarRow +
        AssigneeAvatar.cardSize;
  }

  Widget _columnWrapper({
    required bool flex,
    required bool showRightBorder,
    required Widget child,
  }) {
    final content = showRightBorder
        ? DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: gridLineColor)),
            ),
            child: child,
          )
        : child;
    return flex
        ? Expanded(child: content)
        : SizedBox(width: minColumnWidth, child: content);
  }
}
