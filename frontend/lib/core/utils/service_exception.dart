class ServiceException implements Exception {
  final String message;
  final Object? cause;

  const ServiceException(this.message, [this.cause]);

  @override
  String toString() => message;
}
