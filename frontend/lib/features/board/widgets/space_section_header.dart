import 'package:flutter/material.dart';
import 'package:weaver/shared/models/space.dart';

/// The heading over one Space's part of a layout while several Spaces are
/// shown. Tapping it shows only that Space.
class SpaceSectionHeader extends StatelessWidget {
  const SpaceSectionHeader({
    super.key,
    required this.space,
    required this.onTap,
    this.height,
    this.collapsed = false,
    this.onToggleCollapsed,
  });

  final Space space;
  final VoidCallback onTap;

  /// Fixed for layouts whose rows all share one height (the Roadmap).
  final double? height;

  /// Whether the Space's part of the layout is hidden under this heading.
  /// Only read while [onToggleCollapsed] is set.
  final bool collapsed;

  /// Null for layouts that can't collapse a Space, which hides the chevron.
  final VoidCallback? onToggleCollapsed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onSecondaryContainer;
    final onToggleCollapsed = this.onToggleCollapsed;
    return Material(
      color: theme.colorScheme.secondaryContainer,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                if (onToggleCollapsed != null) ...[
                  IconButton(
                    onPressed: onToggleCollapsed,
                    tooltip: collapsed
                        ? 'Expand ${space.name}'
                        : 'Collapse ${space.name}',
                    icon: Icon(
                      collapsed ? Icons.chevron_right : Icons.expand_more,
                      size: 18,
                      color: foreground,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 24,
                      height: 24,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 4),
                ],
                Icon(Icons.folder_outlined, size: 18, color: foreground),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    space.name,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
