class CustomException implements Exception {
  final Object? _message;
  final Object? _prefix;

  CustomException([this._message, this._prefix]);

  @override
  String toString() {
    return "$_prefix$_message";
  }
}

class FetchDataException extends CustomException {
  FetchDataException([String? message])
      : super(message, "Error During Communication: ");
}

class BadRequestException extends CustomException {
  BadRequestException([message]) : super(message, "Invalid Request: ");
}

class UnauthorisedException extends CustomException {
  UnauthorisedException([message]) : super(message, "Unauthorised: ");
}

class InvalidInputException extends CustomException {
  InvalidInputException([String? message]) : super(message, "Invalid Input: ");
}

/// Thrown after the app has logged the user out because the API rejected the
/// stored token. Callers just show their normal error state; navigation to
/// the login screen is already under way.
class SessionExpiredException extends CustomException {
  SessionExpiredException()
      : super('Session expired, please log in again.', '');
}
