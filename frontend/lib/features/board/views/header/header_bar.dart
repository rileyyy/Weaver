import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';
import 'package:weaver/features/board/views/board_tab.dart';
import 'package:weaver/features/board/views/header/widgets/breadcrumb_bar.dart';
import 'package:weaver/features/board/views/header/widgets/compact_search_field.dart';
import 'package:weaver/features/board/views/header/widgets/current_crumb.dart';
import 'package:weaver/features/board/views/header/widgets/drill_down_button.dart';
import 'package:weaver/features/board/views/header/widgets/header_action_buttons.dart';
import 'package:weaver/features/board/views/header/widgets/search_and_actions.dart';
import 'package:weaver/features/board/views/header/widgets/tab_menu.dart';

/// The board's header. It collapses to one row of icons, and starts
/// collapsed on a phone, where the full header takes too much of the
/// screen. On a phone, and whenever it's collapsed, search is an icon
/// that opens the field.
class HeaderBar extends StatefulWidget {
  const HeaderBar({
    super.key,
    required this.isNarrow,
    required this.viewMenu,
    required this.breadcrumbs,
    required this.onSelectBreadcrumb,
    required this.drillDownHeading,
    required this.drillDownTargets,
    required this.onDrillDown,
    required this.searchController,
    required this.onSearchChanged,
    required this.filtersActive,
    required this.onOpenFilters,
    required this.onLogout,
    required this.tabController,
    this.onOpenAdmin,
    this.onOpenAppearance,
    this.onChangePassword,
  });

  final bool isNarrow;

  /// Picks the open View. It leads the breadcrumb trail, which starts at
  /// that View.
  final Widget viewMenu;
  final List<ScopeCrumb> breadcrumbs;
  final Future<void> Function(int index) onSelectBreadcrumb;
  final String drillDownHeading;
  final List<ScopeCrumb> drillDownTargets;
  final Future<void> Function(ScopeCrumb target) onDrillDown;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  /// Whether a filter set only in the Filters dialog is hiding items.
  final bool filtersActive;
  final VoidCallback onOpenFilters;
  final VoidCallback onLogout;
  final TabController tabController;
  final VoidCallback? onOpenAdmin;
  final VoidCallback? onOpenAppearance;
  final VoidCallback? onChangePassword;

  @override
  State<HeaderBar> createState() => _HeaderBarState();
}

class _HeaderBarState extends State<HeaderBar> {
  /// Not saved: each visit starts from the default for the screen's width.
  late bool _collapsed = widget.isNarrow;
  bool _searchOpen = false;

  /// A search in effect keeps the field showing, so it can't hide items
  /// unnoticed behind a closed search icon.
  bool get _showsSearchField =>
      _searchOpen || widget.searchController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_onSearchTextChanged);
    widget.tabController.addListener(_onTabChanged);
  }

  @override
  void didUpdateWidget(HeaderBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchController != widget.searchController) {
      oldWidget.searchController.removeListener(_onSearchTextChanged);
      widget.searchController.addListener(_onSearchTextChanged);
    }
    if (oldWidget.tabController != widget.tabController) {
      oldWidget.tabController.removeListener(_onTabChanged);
      widget.tabController.addListener(_onTabChanged);
    }
  }

  @override
  void dispose() {
    widget.searchController.removeListener(_onSearchTextChanged);
    widget.tabController.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onSearchTextChanged() => setState(() {});

  /// The collapsed header's tab menu shows which tab is open.
  void _onTabChanged() => setState(() {});

  void _setCollapsed(bool collapsed) => setState(() => _collapsed = collapsed);

  void _openSearch() => setState(() => _searchOpen = true);

  void _closeSearch() => setState(() => _searchOpen = false);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: _collapsed
          ? const EdgeInsets.symmetric(horizontal: 4, vertical: 2)
          : const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      // The header's color runs up behind the status bar; only its content
      // keeps clear of it.
      child: SafeArea(
        bottom: false,
        child: _collapsed ? _collapsedRow() : _expanded(),
      ),
    );
  }

  Widget _collapseButton() => IconButton(
    icon: Icon(_collapsed ? Icons.expand_more : Icons.expand_less),
    tooltip: _collapsed ? 'Expand header' : 'Collapse header',
    onPressed: () => _setCollapsed(!_collapsed),
  );

  Widget _searchButton() => IconButton(
    icon: const Icon(Icons.search),
    tooltip: 'Search',
    onPressed: _openSearch,
  );

  Widget _searchField() => CompactSearchField(
    controller: widget.searchController,
    onSearchChanged: widget.onSearchChanged,
    onClose: _closeSearch,
  );

  /// The scope's title, with a way up a level when there is one.
  Widget _scope() {
    final crumbs = widget.breadcrumbs;
    // Empty until the board's first load names a scope.
    if (crumbs.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        if (crumbs.length > 1)
          IconButton(
            icon: const Icon(Icons.arrow_upward),
            tooltip: 'Up to ${crumbs[crumbs.length - 2].title}',
            onPressed: () =>
                unawaited(widget.onSelectBreadcrumb(crumbs.length - 2)),
          ),
        Flexible(child: CurrentCrumb(crumb: crumbs.last)),
        if (widget.drillDownTargets.isNotEmpty)
          DrillDownButton(
            heading: widget.drillDownHeading,
            targets: widget.drillDownTargets,
            onDrillDown: widget.onDrillDown,
          ),
      ],
    );
  }

  Widget _collapsedRow() => Row(
    children: [
      Expanded(child: _showsSearchField ? _searchField() : _scope()),
      if (!_showsSearchField) _searchButton(),
      HeaderActionButtons(
        filtersActive: widget.filtersActive,
        onOpenFilters: widget.onOpenFilters,
      ),
      TabMenu(tabController: widget.tabController),
      _collapseButton(),
    ],
  );

  Widget _expanded() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.isNarrow) ..._narrowRows() else _wideRow(),
      TabBar(
        controller: widget.tabController,
        isScrollable: widget.isNarrow,
        tabAlignment: widget.isNarrow ? TabAlignment.start : TabAlignment.fill,
        tabs: [for (final tab in BoardTab.values) Tab(text: tab.label)],
      ),
    ],
  );

  BreadcrumbBar _breadcrumbBar() => BreadcrumbBar(
    leading: widget.viewMenu,
    breadcrumbs: widget.breadcrumbs,
    onSelect: widget.onSelectBreadcrumb,
    drillDownHeading: widget.drillDownHeading,
    drillDownTargets: widget.drillDownTargets,
    onDrillDown: widget.onDrillDown,
  );

  /// The actions get a row of their own above the trail, and the app's
  /// name is left out: a phone has no room to spare.
  List<Widget> _narrowRows() => [
    Row(
      children: [
        Expanded(
          child: _showsSearchField ? _searchField() : const SizedBox.shrink(),
        ),
        if (!_showsSearchField) _searchButton(),
        HeaderActionButtons(
          filtersActive: widget.filtersActive,
          onOpenFilters: widget.onOpenFilters,
          onLogout: widget.onLogout,
          onOpenAdmin: widget.onOpenAdmin,
          onOpenAppearance: widget.onOpenAppearance,
          onChangePassword: widget.onChangePassword,
        ),
        _collapseButton(),
      ],
    ),
    _breadcrumbBar(),
  ];

  Widget _wideRow() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [_breadcrumbBar()],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          'Weaver',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      Expanded(
        child: Row(
          children: [
            Expanded(
              child: SearchAndActions(
                controller: widget.searchController,
                onSearchChanged: widget.onSearchChanged,
                filtersActive: widget.filtersActive,
                onOpenFilters: widget.onOpenFilters,
                onLogout: widget.onLogout,
                onOpenAdmin: widget.onOpenAdmin,
                onOpenAppearance: widget.onOpenAppearance,
                onChangePassword: widget.onChangePassword,
              ),
            ),
            _collapseButton(),
          ],
        ),
      ),
    ],
  );
}
