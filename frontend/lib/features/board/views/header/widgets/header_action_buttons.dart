import 'package:flutter/material.dart';

/// The header's Filters, Appearance, Admin, Change-password and Sign-out
/// buttons.
class HeaderActionButtons extends StatelessWidget {
  const HeaderActionButtons({
    super.key,
    required this.filtersActive,
    required this.onOpenFilters,
    this.onLogout,
    this.onOpenAdmin,
    this.onOpenAppearance,
    this.onChangePassword,
  });

  /// Marks the Filters button while a filter that lives only in its dialog
  /// is hiding items, so it can't go unnoticed.
  final bool filtersActive;
  final VoidCallback onOpenFilters;

  /// Null leaves out the Sign-out button, e.g. in the collapsed header.
  final VoidCallback? onLogout;

  /// Null leaves out the Admin button, for users who aren't admins.
  final VoidCallback? onOpenAdmin;

  /// Null leaves out the Appearance button, e.g. in the collapsed header.
  final VoidCallback? onOpenAppearance;

  /// Null leaves out the Change-password button, e.g. in the collapsed header.
  final VoidCallback? onChangePassword;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Badge(
            isLabelVisible: filtersActive,
            smallSize: 8,
            child: const Icon(Icons.filter_list),
          ),
          tooltip: filtersActive ? 'Filters (a date range is set)' : 'Filters',
          onPressed: onOpenFilters,
        ),
        if (onOpenAppearance case final openAppearance?)
          IconButton(
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Appearance',
            onPressed: openAppearance,
          ),
        if (onOpenAdmin case final openAdmin?)
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Admin',
            onPressed: openAdmin,
          ),
        if (onChangePassword case final changePassword?)
          IconButton(
            icon: const Icon(Icons.password),
            tooltip: 'Change password',
            onPressed: changePassword,
          ),
        if (onLogout case final logout?)
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: logout,
          ),
      ],
    );
  }
}
