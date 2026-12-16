import 'dart:async';

import 'package:datebook/data/services/files/file_pick_service.dart';
import 'package:flutter/services.dart';

/// Files opened in or shared to Datebook from another app (spec 012 story
/// 2.1).
abstract interface class OpenedFileService {
  /// The file the app was launched with, if any, then each one after.
  Stream<PickedFile> get files;
}

/// Talks to the bridge in `SceneDelegate.swift` and `MainActivity.kt`, which
/// keep files that arrive before Dart listens.
final class OpenedFileServiceLocal implements OpenedFileService {
  OpenedFileServiceLocal();

  static const _channel = MethodChannel('datebook/opened_files');

  late final _controller = StreamController<PickedFile>.broadcast(
    onListen: _listen,
  );
  var _listening = false;

  @override
  Stream<PickedFile> get files => _controller.stream;

  void _listen() {
    if (_listening) return;
    _listening = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened') _controller.add(_file(call.arguments));
    });
    unawaited(
      _channel
          .invokeListMethod<Object?>('listen')
          .then((waiting) => waiting?.map(_file).forEach(_controller.add))
          .catchError((Object _) {}, test: (e) => e is MissingPluginException),
    );
  }

  static PickedFile _file(Object? arguments) {
    final map = arguments! as Map<Object?, Object?>;
    return (name: map['name']! as String, bytes: map['bytes']! as Uint8List);
  }
}
