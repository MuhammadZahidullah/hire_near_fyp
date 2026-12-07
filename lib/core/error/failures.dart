/// Errors the data layer turns into readable messages, so view models
/// never need to know about Firebase exception types.
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => 'AuthFailure: $message';
}
