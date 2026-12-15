import 'package:flutter/material.dart';
import 'package:weaver/features/board/views/board_tab.dart';

/// Switches the board's tab from the collapsed header, which has no room
/// for the tab bar.
class TabMenu extends StatelessWidget {
  const TabMenu({super.key, required this.tabController});

  final TabController tabController;

  @override
  Widget build(BuildContext context) {
    final current = BoardTab.values[tabController.index];
    return PopupMenuButton<BoardTab>(
      icon: const Icon(Icons.view_carousel_outlined),
      tooltip: 'Tab: ${current.label}',
      onSelected: (tab) => tabController.animateTo(tab.index),
      itemBuilder: (_) => [
        for (final tab in BoardTab.values)
          CheckedPopupMenuItem(
            value: tab,
            checked: tab == current,
            child: Text(tab.label),
          ),
      ],
    );
  }
}
