import 'package:datebook/data/services/files/file_pick_service.dart';
import 'package:datebook/data/services/files/opened_file_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('datebook/opened_files');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Map<String, Object> file(String name) => {
    'name': name,
    'bytes': Uint8List.fromList([1, 2]),
  };

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('S2.1 a file the app was launched with comes first', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'listen' ? [file('mum.vcf')] : null,
    );
    final files = <PickedFile>[];
    OpenedFileServiceLocal().files.listen(files.add);
    await pumpEventQueue();

    expect(files.single.name, 'mum.vcf');
    expect(files.single.bytes, [1, 2]);
  });

  test('S2.1 a file opened later arrives on the same stream', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => <Object>[]);
    final files = <PickedFile>[];
    OpenedFileServiceLocal().files.listen(files.add);
    await pumpEventQueue();

    await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(
        MethodCall('opened', file('family.datebook')),
      ),
      (_) {},
    );

    expect(files.single.name, 'family.datebook');
  });

  test('S2.1 no bridge means no files, and no error', () async {
    final files = <PickedFile>[];
    OpenedFileServiceLocal().files.listen(files.add);
    await pumpEventQueue();

    expect(files, isEmpty);
  });
}
