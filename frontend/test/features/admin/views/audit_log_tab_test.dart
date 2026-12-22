import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/admin/admin_audit_log_view_model.dart';
import 'package:weaver/features/admin/views/audit_log_tab.dart';

import '../fakes/fake_admin_audit_log_repository.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  late FakeAdminAuditLogRepository repository;
  late AdminAuditLogViewModel viewModel;

  Future<void> pumpTab(WidgetTester tester) async {
    await tester.pumpWidget(_host(AuditLogTab(viewModel: viewModel)));
    await tester.pumpAndSettle();
  }

  setUp(() {
    repository = FakeAdminAuditLogRepository([
      auditEntry(2, at: DateTime(2026, 12, 22, 9, 30)),
      auditEntry(
        1,
        actorId: 'bob-id',
        actorName: 'bob',
        action: 'user.passwordReset',
        targetName: 'member',
        details: null,
      ),
    ]);
    viewModel = AdminAuditLogViewModel(repository);
  });

  tearDown(() => viewModel.dispose());

  testWidgets('loads when shown, and lists each action, target and admin', (
    tester,
  ) async {
    await pumpTab(tester);

    expect(repository.calls, ['list 0 {}']);
    expect(find.text('Renamed user: Morgan'), findsOneWidget);
    expect(find.textContaining('by alice'), findsOneWidget);
    expect(find.text('Reset password: member'), findsOneWidget);
  });

  testWidgets('expanding an entry shows its details', (tester) async {
    await pumpTab(tester);

    await tester.tap(find.text('Renamed user: Morgan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset password: member'));
    await tester.pumpAndSettle();

    expect(find.textContaining('"before": "member"'), findsOneWidget);
    expect(find.text('No further details.'), findsOneWidget);
  });

  testWidgets("narrowing to an entry's admin shows a chip that clears it", (
    tester,
  ) async {
    await pumpTab(tester);
    await tester.tap(find.text('Reset password: member'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Only bob'));
    await tester.pumpAndSettle();

    expect(find.text('Renamed user: Morgan'), findsNothing);
    expect(find.widgetWithText(InputChip, 'By bob'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(InputChip, 'By bob'),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(InputChip), findsNothing);
    expect(find.text('Renamed user: Morgan'), findsOneWidget);
  });

  testWidgets('says so when nothing is recorded', (tester) async {
    repository.entries = [];

    await pumpTab(tester);

    expect(find.text('Nothing recorded yet.'), findsOneWidget);
  });
}
