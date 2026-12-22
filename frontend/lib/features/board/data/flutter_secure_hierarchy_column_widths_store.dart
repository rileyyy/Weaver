import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/features/board/data/hierarchy_column_widths_store.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';

/// Not secret; it lives in secure storage because that plugin is already
/// how the session survives a restart, and a second storage plugin isn't
/// worth it for one value.
@LazySingleton(as: HierarchyColumnWidthsStore)
class FlutterSecureHierarchyColumnWidthsStore
    implements HierarchyColumnWidthsStore {
  static const _key = 'hierarchy_column_widths';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<HierarchyColumnWidths> read() async {
    try {
      final stored = await _storage.read(key: _key);
      if (stored == null) return HierarchyColumnWidths();
      return HierarchyColumnWidths.fromJson(jsonDecode(stored));
    } on Exception {
      // Unreadable storage or damaged JSON only means the default widths.
      return HierarchyColumnWidths();
    }
  }

  @override
  Future<void> write(HierarchyColumnWidths widths) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(widths.toJson()));
    } on Exception {
      // The widths still apply until the app closes.
    }
  }
}
