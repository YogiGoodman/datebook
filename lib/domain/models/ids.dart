import 'package:uuid/uuid.dart';

/// A UUID version 4, so ids stay stable across export and import (A17).
String newId() => const Uuid().v4();
