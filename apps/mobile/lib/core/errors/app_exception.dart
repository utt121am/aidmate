class AppException implements Exception {
  const AppException(this.message, {this.cause});
  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Session expired. Please sign in again.']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'The requested item was not found.']);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}
