import 'package:datebook/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Result.ok holds its value', () {
    const result = Result.ok(42);

    expect(result, isA<Ok<int>>());
    expect((result as Ok<int>).value, 42);
  });

  test('Result.err holds its error and stack trace', () {
    final trace = StackTrace.current;
    final result = Result<int>.err('disk full', trace);

    expect(result, isA<Err<int>>());
    expect((result as Err<int>).error, 'disk full');
    expect(result.stackTrace, trace);
  });

  test('guard returns Ok when the action completes', () async {
    final result = await Result.guard(() async => 'saved');

    expect(result, isA<Ok<String>>());
    expect((result as Ok<String>).value, 'saved');
  });

  test('guard returns Err when the action throws', () async {
    final result = await Result.guard<String>(
      () async => throw StateError('locked'),
    );

    expect(result, isA<Err<String>>());
    expect((result as Err<String>).error, isA<StateError>());
    expect(result.stackTrace, isNotNull);
  });

  test('a switch over Result is exhaustive', () {
    String describe(Result<int> result) => switch (result) {
      Ok(:final value) => 'ok $value',
      Err(:final error) => 'err $error',
    };

    expect(describe(const Ok(1)), 'ok 1');
    expect(describe(const Err('no')), 'err no');
  });
}
