import 'package:injectable/injectable.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/core/presentation/view_model.dart';
import 'package:weaver/features/admin/data/admin_audit_log_repository.dart';
import 'package:weaver/features/admin/models/admin_audit_entry.dart';
import 'package:weaver/features/admin/models/admin_audit_filter.dart';

/// The Admin page's Audit log tab: what admins changed, newest first, a page
/// at a time, optionally narrowed to one admin or one action. Changing the
/// filter starts again from the first page.
@injectable
class AdminAuditLogViewModel extends ViewModel {
  AdminAuditLogViewModel(this._repository);

  final AdminAuditLogRepository _repository;

  List<AdminAuditEntry> _entries = const [];
  AdminAuditFilter _filter = const AdminAuditFilter();
  int? _nextOffset;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _loadError;
  bool _isLoadingMore = false;
  String? _loadMoreError;
  int _loadGeneration = 0;

  List<AdminAuditEntry> get entries => _entries;
  AdminAuditFilter get filter => _filter;

  /// Only true for the first load; later ones keep showing the list.
  bool get isLoading => _isLoading && !_hasLoaded;
  String? get loadError => _loadError;
  bool get hasMore => _nextOffset != null;
  bool get isLoadingMore => _isLoadingMore;
  String? get loadMoreError => _loadMoreError;

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _isLoading = true;
    _loadError = null;
    notifyIfActive();
    try {
      final page = await _repository.list(offset: 0, filter: _filter);
      if (generation != _loadGeneration) return;
      _entries = page.entries;
      _nextOffset = page.nextOffset;
      _hasLoaded = true;
    } on ApiException {
      if (generation != _loadGeneration) return;
      _loadError = 'Could not load the audit log. Check your connection.';
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyIfActive();
      }
    }
  }

  Future<void> loadMore() async {
    final offset = _nextOffset;
    if (offset == null || _isLoadingMore) return;
    final generation = _loadGeneration;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyIfActive();
    try {
      final page = await _repository.list(offset: offset, filter: _filter);
      if (generation != _loadGeneration) return;
      _entries = [..._entries, ...page.entries];
      _nextOffset = page.nextOffset;
    } on ApiException {
      if (generation != _loadGeneration) return;
      _loadMoreError = 'Could not load more entries. Try again.';
    } finally {
      _isLoadingMore = false;
      notifyIfActive();
    }
  }

  Future<void> showOnlyActorOf(AdminAuditEntry entry) =>
      _applyFilter(_filter.withActorOf(entry));

  Future<void> showOnlyActionOf(AdminAuditEntry entry) =>
      _applyFilter(_filter.withActionOf(entry));

  Future<void> clearActorFilter() => _applyFilter(_filter.withoutActor());

  Future<void> clearActionFilter() => _applyFilter(_filter.withoutAction());

  Future<void> _applyFilter(AdminAuditFilter filter) {
    _filter = filter;
    return load();
  }
}
