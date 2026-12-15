import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/core/theme/appearance.dart';
import 'package:weaver/core/theme/appearance_store.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';

/// Not secret; it lives in secure storage because that plugin is already
/// how the session survives a restart, and a second storage plugin isn't
/// worth it for two values.
@LazySingleton(as: AppearanceStore)
class FlutterSecureAppearanceStore implements AppearanceStore {
  static const _schemeKey = 'appearance_scheme';
  static const _modeKey = 'appearance_mode';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<Appearance> read() async {
    try {
      final scheme = await _storage.read(key: _schemeKey);
      final mode = await _storage.read(key: _modeKey);
      return Appearance(
        scheme: ColourSchemeChoice.named(scheme),
        mode: ThemeMode.values.firstWhere(
          (value) => value.name == mode,
          orElse: () => ThemeMode.system,
        ),
      );
    } on Exception {
      // Unreadable storage only means the standard look.
      return const Appearance();
    }
  }

  @override
  Future<void> write(Appearance appearance) async {
    try {
      await _storage.write(key: _schemeKey, value: appearance.scheme.name);
      await _storage.write(key: _modeKey, value: appearance.mode.name);
    } on Exception {
      // The choice still applies until the app closes.
    }
  }
}
