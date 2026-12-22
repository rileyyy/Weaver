import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_admin_audit_log_repository.dart';

void main() {
  test('a known action reads as a phrase, an unknown one as its code', () {
    expect(
      auditEntry(1, action: 'agent.keyIssued').actionLabel,
      'Issued API key',
    );
    expect(auditEntry(1, action: 'future.thing').actionLabel, 'future.thing');
  });

  test('the server settings, which have no name, are named by their kind', () {
    final entry = auditEntry(
      1,
      action: 'serverSettings.timeZoneChanged',
      targetType: 'serverSettings',
      targetName: null,
    );

    expect(entry.targetLabel, 'Server settings');
  });
}
