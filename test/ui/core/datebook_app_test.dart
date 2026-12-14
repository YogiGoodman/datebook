import 'package:datebook/ui/core/datebook_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/builders/builders.dart';
import '../../../testing/fakes/fake_app.dart';
import '../../../testing/fakes/fake_library.dart';
import '../../../testing/fakes/fake_notification_service.dart';

void main() {
  late FakeLibrary library;
  late FakeNotificationService notifications;

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: fakeAppOverrides(
          library: library,
          notifications: notifications,
        ),
        child: const DatebookApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    library = FakeLibrary()
      ..people['mum'] = aPerson(id: 'mum')
      ..occasions['birthday'] = anOccasion(id: 'birthday', month: 3)
      ..occasionPeople['birthday'] = ['mum'];
    notifications = FakeNotificationService();
  });

  testWidgets('S3.2 reminders are booked when the app starts', (tester) async {
    await pumpApp(tester);

    expect(notifications.onTap, isNotNull);
    expect(notifications.pending.values.single.title, '2027-3');
  });

  testWidgets('S3.2 reminders are rebooked on resume', (tester) async {
    await pumpApp(tester);
    final before = notifications.replaceCount;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(notifications.replaceCount, greaterThan(before));
  });

  testWidgets('FR-012 starting never asks for permission', (tester) async {
    await pumpApp(tester);

    expect(notifications.permissionRequests, 0);
  });

  testWidgets('S7.1 a tapped notification opens its route', (tester) async {
    await pumpApp(tester);

    notifications.onTap!('/coming-up?month=2027-01');
    await tester.pumpAndSettle();

    final router = Router.of(tester.element(find.text('Coming up')));
    expect(
      router.routeInformationProvider!.value.uri.toString(),
      '/coming-up?month=2027-01',
    );
  });

  testWidgets('S7.2 the notification that opened the app is followed', (
    tester,
  ) async {
    notifications.launch = '/coming-up?card=birthday';
    await pumpApp(tester);

    final router = Router.of(tester.element(find.text('Coming up')));
    expect(
      router.routeInformationProvider!.value.uri.toString(),
      '/coming-up?card=birthday',
    );
  });
}
