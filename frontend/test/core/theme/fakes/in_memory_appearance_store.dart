import 'package:weaver/core/theme/appearance.dart';
import 'package:weaver/core/theme/appearance_store.dart';

class InMemoryAppearanceStore implements AppearanceStore {
  InMemoryAppearanceStore([this.stored = const Appearance()]);

  Appearance stored;
  int writes = 0;

  @override
  Future<Appearance> read() async => stored;

  @override
  Future<void> write(Appearance appearance) async {
    writes++;
    stored = appearance;
  }
}
