import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/admin/admin_audit_log_view_model.dart';
import 'package:weaver/features/admin/models/admin_audit_action.dart';
import 'package:weaver/features/admin/widgets/admin_audit_entry_tile.dart';
import 'package:weaver/features/admin/widgets/admin_list_frame.dart';

/// What admins have changed, newest first (ADR-0011): one collapsed row per
/// action, expanding to its details. Read-only; nothing here can change or
/// remove an entry.
class AuditLogTab extends StatefulWidget {
  const AuditLogTab({super.key, required this.viewModel});

  final AdminAuditLogViewModel viewModel;

  @override
  State<AuditLogTab> createState() => _AuditLogTabState();
}

class _AuditLogTabState extends State<AuditLogTab> {
  AdminAuditLogViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    // TabBarView builds a tab again each time it's shown, so this reloads on
    // every visit and picks up what the admin just changed on the other tabs.
    unawaited(viewModel.load());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => AdminListFrame(
        isLoading: viewModel.isLoading,
        loadError: viewModel.loadError,
        onRetry: viewModel.load,
        header: viewModel.filter.isEmpty ? null : _filterChips(),
        description:
            'Every change an admin has made, newest first. Expand an entry '
            'for what changed.',
        child: viewModel.entries.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Nothing recorded yet.'),
              )
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount:
                    viewModel.entries.length + (viewModel.hasMore ? 1 : 0),
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (index == viewModel.entries.length) return _loadMore();
                  final entry = viewModel.entries[index];
                  return AdminAuditEntryTile(
                    key: ValueKey(entry.id),
                    entry: entry,
                    onOnlyActor: () =>
                        unawaited(viewModel.showOnlyActorOf(entry)),
                    onOnlyAction: () =>
                        unawaited(viewModel.showOnlyActionOf(entry)),
                  );
                },
              ),
      ),
    );
  }

  Widget _filterChips() {
    final filter = viewModel.filter;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (filter.actorName case final name?)
          InputChip(
            label: Text('By $name'),
            onDeleted: () => unawaited(viewModel.clearActorFilter()),
          ),
        if (filter.action case final action?)
          InputChip(
            label: Text(describeAdminAuditAction(action)),
            onDeleted: () => unawaited(viewModel.clearActionFilter()),
          ),
      ],
    );
  }

  Widget _loadMore() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        if (viewModel.loadMoreError case final error?)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(error),
          ),
        viewModel.isLoadingMore
            ? const CircularProgressIndicator()
            : OutlinedButton(
                onPressed: () => unawaited(viewModel.loadMore()),
                child: const Text('Load more'),
              ),
      ],
    ),
  );
}
