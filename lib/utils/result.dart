/// The outcome of an operation that can fail for a reason outside the code,
/// such as storage, a permission or a malformed file (A8).
///
/// Programming errors still throw; a [Result] is for failures the person can
/// act on, so the UI can always show something useful.
sealed class Result<T> {
  const Result();

  /// A success holding [value].
  const factory Result.ok(T value) = Ok<T>;

  /// A failure holding [error].
  const factory Result.err(Object error, [StackTrace? stackTrace]) = Err<T>;

  /// Runs [action], returning its value as [Ok], or anything it throws as
  /// [Err].
  static Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on Object catch (error, stackTrace) {
      return Err(error, stackTrace);
    }
  }
}

/// A successful [Result].
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  String toString() => 'Ok($value)';
}

/// A failed [Result]. Named `Err` so it never shadows `dart:core`'s `Error`.
final class Err<T> extends Result<T> {
  const Err(this.error, [this.stackTrace]);

  final Object error;
  final StackTrace? stackTrace;

  @override
  String toString() => 'Err($error)';
}
