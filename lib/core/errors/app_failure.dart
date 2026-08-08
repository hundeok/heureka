enum AppFailureCode {
  packRead,
  packParse,
  invalidPack,
  missingDiscovery,
  database,
}

class AppFailure implements Exception {
  const AppFailure(this.code, this.message, {this.cause});

  final AppFailureCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'AppFailure($code, $message)';
}
