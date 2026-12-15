import 'package:weaver/core/theme/appearance.dart';

/// Keeps the [Appearance] chosen on this device. It belongs to the device,
/// not the account, so it applies on the sign-in screen too.
abstract class AppearanceStore {
  Future<Appearance> read();

  Future<void> write(Appearance appearance);
}
