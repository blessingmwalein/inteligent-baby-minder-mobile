enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  rateLimited,
  server,
  unknown,
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message, {this.type = ApiErrorType.unknown});

  final int statusCode;
  final String message;
  final ApiErrorType type;

  factory ApiException.fromStatus(int status, String body) {
    final type = switch (status) {
      401 => ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      429 => ApiErrorType.rateLimited,
      >= 500 && < 600 => ApiErrorType.server,
      _ => ApiErrorType.unknown,
    };
    return ApiException(status, body, type: type);
  }

  String get userMessage {
    switch (type) {
      case ApiErrorType.network:
        return 'You appear to be offline. Check your connection and try again.';
      case ApiErrorType.timeout:
        return 'The server took too long to respond. Tap to retry.';
      case ApiErrorType.unauthorized:
        return 'Your session expired. Please log in again.';
      case ApiErrorType.forbidden:
        return 'You don\'t have permission to do that.';
      case ApiErrorType.notFound:
        return 'We couldn\'t find what you were looking for.';
      case ApiErrorType.rateLimited:
        return 'Too many requests. Give it a moment and try again.';
      case ApiErrorType.server:
        return 'Something went wrong on our end. Tap to retry.';
      case ApiErrorType.unknown:
        return 'Something went wrong. Tap to retry.';
    }
  }

  @override
  String toString() => 'ApiException($statusCode/${type.name}): $message';
}
