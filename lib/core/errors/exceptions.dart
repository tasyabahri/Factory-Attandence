/// Custom exception hierarchy for the data layer.
///
/// These exceptions are thrown by data sources and converted into [Failure]
/// objects inside repository implementations. They should *never* reach the
/// presentation layer directly.

/// Thrown when a Firestore / HTTP server call fails.
class ServerException implements Exception {
  const ServerException({this.message = 'Server error occurred.'});

  final String message;

  @override
  String toString() => 'ServerException: $message';
}

/// Thrown when there is no active internet connection.
class NetworkException implements Exception {
  const NetworkException({
    this.message = 'No internet connection.',
  });

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when a required Firestore document does not exist.
class NotFoundException implements Exception {
  const NotFoundException({this.message = 'Document not found.'});

  final String message;

  @override
  String toString() => 'NotFoundException: $message';
}

/// Thrown when JSON-to-model mapping fails.
class ParseException implements Exception {
  const ParseException({this.message = 'Failed to parse response data.'});

  final String message;

  @override
  String toString() => 'ParseException: $message';
}

/// Thrown when the current user is not authenticated.
class UnauthorizedException implements Exception {
  const UnauthorizedException({this.message = 'User is not authenticated.'});

  final String message;

  @override
  String toString() => 'UnauthorizedException: $message';
}

/// Thrown when the employee tries to check in more than once per day.
class AlreadyCheckedInException implements Exception {
  const AlreadyCheckedInException({
    this.message = 'Already checked in for today.',
  });

  final String message;

  @override
  String toString() => 'AlreadyCheckedInException: $message';
}
