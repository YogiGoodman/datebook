import 'package:datebook/config/dependencies.dart';
import 'package:datebook/ui/settings/view_models/settings_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/fake_app.dart';
import '../../../../testing/fakes/fake_library.dart';
import '../../../../testing/fakes/fake_notification_service.dart';

void main() {
  late FakeLibrary library;
  late ProviderContainer container;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    library = FakeLibrary();
    container = ProviderContainer(
      overrides: [
        ...fakeAppOverrides(
          library: library,
          notifications: FakeNotificationService()..allowed = true,
        ),
        appResumesProvider.overrideWithValue(const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<SettingsState> settle() async {
    await pumpEventQueue();
    return container.read(settingsViewModelProvider.future);
  }

  test('FR-002 changes go through SettingsRepository', () async {
    final sub = container.listen(settingsViewModelProvider, (_, _) {});
    addTearDown(sub.close);
    final first = await settle();
    expect(first.reminders.digestEnabled, isTrue);
    expect(first.version, '1.2.3');

    final viewModel = container.read(settingsViewModelProvider.notifier);
    await viewModel.digest(on: false);
    await viewModel.time(18, 45);

    expect(library.settings['digest.enabled'], 'false');
    expect(library.settings['digest.time'], '18:45');
    final now = await settle();
    expect(now.reminders.digestEnabled, isFalse);
    expect((now.reminders.hour, now.reminders.minute), (18, 45));
  });
}
