import 'package:datebook/utils/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The composition root: one provider per repository, service and use case.
// Tests override these with fakes (A3, docs/architecture/overview.md).

/// The source of "now" for every layer (C4).
final clockProvider = Provider<Clock>((ref) => const SystemClock());
