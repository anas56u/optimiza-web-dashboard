class ServerException implements Exception {
  final String error;
  final String details;

  ServerException({
    required this.error,
    required this.details,
  });
}

class CacheException implements Exception {}