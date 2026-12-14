/// The outcome of an operation that can fail for a reason outside the code
/// (A8).
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;

  const factory Result.err(Object error, [StackTrace? stackTrace]) = Err<T>;

  /// Catches anything [action] throws as an [Err].
  static Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on Object catch (error, stackTrace) {
      return Err(error, stackTrace);
    }
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  String toString() => 'Ok($value)';
}

/// Named `Err` so it doesn't shadow `dart:core`'s `Error`.
final class Err<T> extends Result<T> {
  const Err(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;

  @override
  String toString() => 'Err($error)';
}
