import 'package:injectable/injectable.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/core/network/network_exception.dart';
import 'package:weaver/core/presentation/view_model.dart';
import 'package:weaver/features/quick_capture/data/capture_space_store.dart';
import 'package:weaver/features/quick_capture/data/quick_capture_repository.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/shared/data/current_user.dart';
import 'package:weaver/shared/data/space_repository.dart';
import 'package:weaver/shared/data/status_repository.dart';
import 'package:weaver/shared/models/space.dart';
import 'package:weaver/shared/models/work_item.dart';

/// The quick-capture sheet's state: which Space to save to, and a save that
/// creates the item and then adds its When, link and files.
///
/// A save that fails part-way remembers how far it got, so trying again
/// finishes the remaining steps rather than creating a second item. There
/// is no offline queue (the app has none to share); a failed save keeps
/// everything in the sheet and says so.
@injectable
class QuickCaptureViewModel extends ViewModel {
  QuickCaptureViewModel(
    this._spaces,
    this._statuses,
    this._repository,
    this._spaceStore,
    this._currentUser,
  );

  static const String offlineError =
      "Couldn't reach the server. Your capture is still here; try again "
      "when you're back online.";
  static const String loadErrorMessage = "Couldn't load your Spaces.";

  final SpaceRepository _spaces;
  final StatusRepository _statuses;
  final QuickCaptureRepository _repository;
  final CaptureSpaceStore _spaceStore;
  final CurrentUser _currentUser;

  List<Space> spaces = const [];
  String? selectedSpaceId;
  bool isLoading = true;
  String? loadError;
  bool isSaving = false;
  String? error;

  WorkItem? _created;
  bool _whenSet = false;
  bool _linkAdded = false;
  int _filesAttached = 0;

  /// Once the item exists, its Space and title are settled: a retry only
  /// finishes what's left.
  bool get isCreated => _created != null;

  Future<void> load() async {
    isLoading = true;
    loadError = null;
    notifyIfActive();
    try {
      spaces = await _spaces.loadSpaces();
      final remembered = await _rememberedSpaceId();
      selectedSpaceId = spaces.any((s) => s.id == remembered)
          ? remembered
          : spaces.firstOrNull?.id;
    } on ApiException catch (e) {
      loadError = e is NetworkException ? offlineError : loadErrorMessage;
    } finally {
      isLoading = false;
      notifyIfActive();
    }
  }

  void selectSpace(String spaceId) {
    if (isCreated) return;
    selectedSpaceId = spaceId;
    notifyIfActive();
  }

  /// Answers the finished item, or null when something failed ([error]
  /// says what).
  Future<WorkItem?> save({
    required String title,
    String? description,
    String? when,
    String? url,
    List<SharedFile> files = const [],
  }) async {
    final spaceId = selectedSpaceId;
    if (spaceId == null || title.trim().isEmpty || isSaving) return null;

    isSaving = true;
    error = null;
    notifyIfActive();
    try {
      var item = _created ??= await _create(spaceId, title, description);
      final whenPhrase = when?.trim() ?? '';
      if (whenPhrase.isNotEmpty && !_whenSet) {
        item = _created = await _repository.setWhen(item, whenPhrase);
        _whenSet = true;
      }
      if (url != null && !_linkAdded) {
        await _repository.addUrlLink(item.id, url);
        _linkAdded = true;
      }
      for (final file in files.skip(_filesAttached)) {
        await _repository.attachFile(item.id, file);
        _filesAttached++;
      }
      await _rememberSpace(spaceId);
      return item;
    } on ApiException catch (e) {
      error = _messageFor(e);
      return null;
    } finally {
      isSaving = false;
      notifyIfActive();
    }
  }

  Future<WorkItem> _create(
    String spaceId,
    String title,
    String? description,
  ) async {
    final statuses = await _statuses.loadStatuses(spaceId);
    if (statuses.isEmpty) {
      throw const ApiException('That Space has no statuses to add items to.');
    }
    final trimmedDescription = description?.trim() ?? '';
    return _repository.createItem(
      spaceId: spaceId,
      // New items start in the Space's first column, as on the board.
      statusId: statuses.first.id,
      title: title.trim(),
      description: trimmedDescription.isEmpty ? null : trimmedDescription,
    );
  }

  String _messageFor(ApiException e) {
    final reason = e is NetworkException ? offlineError : e.detail ?? e.message;
    final created = _created;
    if (created == null) return reason;
    return 'Added #${created.number}, but not everything was saved: $reason '
        'Try again to finish.';
  }

  Future<String?> _rememberedSpaceId() async {
    final userId = _currentUser.currentUserId;
    return userId == null ? null : _spaceStore.read(userId);
  }

  Future<void> _rememberSpace(String spaceId) async {
    final userId = _currentUser.currentUserId;
    if (userId != null) await _spaceStore.write(userId, spaceId);
  }
}
