import 'dart:typed_data';
import 'dart:ui';

import 'package:datebook/config/dependencies.dart';
import 'package:datebook/utils/result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hands a picture of one card to the share sheet (spec 006 FR-002, D124).
Future<Result<void>> shareCardImage(
  WidgetRef ref,
  String name,
  Uint8List png, {
  Rect? origin,
}) => Result.guard(
  () => ref.read(shareServiceProvider).shareFile(name, png, origin: origin),
);
