import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/shared/models/work_item.dart';

/// The writes a quick capture makes, one per step, so a capture that fails
/// part-way can retry only the steps that haven't happened yet instead of
/// creating the item twice.
abstract class QuickCaptureRepository {
  /// Creates a top-level item in [spaceId].
  Future<WorkItem> createItem({
    required String spaceId,
    required String statusId,
    required String title,
    String? description,
  });

  /// Sets the item's When phrase; answers with the updated item.
  Future<WorkItem> setWhen(WorkItem item, String when);

  Future<void> addUrlLink(String workItemId, String url);

  Future<void> attachFile(String workItemId, SharedFile file);
}
