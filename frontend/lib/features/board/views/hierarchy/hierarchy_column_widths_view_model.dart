import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:weaver/core/presentation/view_model.dart';
import 'package:weaver/features/board/data/hierarchy_column_widths_store.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';

/// The Hierarchy view's column widths, remembered on the device. A
/// singleton so the widths survive the view being rebuilt on every tab
/// switch: storage is read once per run, and later visits show the right
/// widths from the first frame.
@lazySingleton
class HierarchyColumnWidthsViewModel extends ViewModel {
  HierarchyColumnWidthsViewModel(this._store);

  final HierarchyColumnWidthsStore _store;
  HierarchyColumnWidths _widths = HierarchyColumnWidths();
  Future<void>? _loading;
  bool _resized = false;

  HierarchyColumnWidths get widths => _widths;

  /// Reads the stored widths the first time; later calls wait on that read.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final stored = await _store.read();
    // A drag that beat the read is newer than what's stored.
    if (_resized) return;
    _widths = stored;
    notifyIfActive();
  }

  /// Applies a drag step at once; [saveResize] stores the result when the
  /// drag ends, so storage isn't written on every pointer move.
  void resize(HierarchyColumn column, double deltaX) {
    _resized = true;
    _widths = _widths.resized(column, deltaX);
    notifyIfActive();
  }

  void saveResize() => unawaited(_store.write(_widths));
}
