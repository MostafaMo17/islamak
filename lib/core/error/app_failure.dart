enum AppFailureKind {
  /// The feature has no native implementation on this platform or build.
  unsupported,
  permissionDenied,

  /// Something the user has to switch on, such as location.
  serviceDisabled,
  notFound,
  platform,
  invalidData,
}

final class AppFailure {
  const AppFailure(this.kind, [this.message]);

  final AppFailureKind kind;

  /// Diagnostic detail for logs, not user-facing copy.
  final String? message;

  @override
  String toString() => 'AppFailure(${kind.name}, $message)';
}
