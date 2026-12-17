import 'dart:ui';

import 'package:datebook/data/services/share/share_service.dart';

final class FakeShareService implements ShareService {
  /// Every file shared, in order.
  final shared = <({String name, List<int> bytes, Rect? origin})>[];

  @override
  Future<void> shareFile(String name, List<int> bytes, {Rect? origin}) async =>
      shared.add((name: name, bytes: bytes, origin: origin));
}
