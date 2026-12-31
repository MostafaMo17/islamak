enum AppFailureKind {
  /// The feature has no native implementation on this platform or build.
  unsupported,
  permissionDenied,

  /// Something the user has to switch on, such as location.
  serviceDisabled,
  notFound,
  platform,
  invalidData,

  /// No connection, or it broke too often.
  network,

  /// By the user, so there is nothing to report.
  cancelled,
}

final class AppFailure {
  const AppFailure(this.kind, [this.message]);

  final AppFailureKind kind;

  /// Diagnostic detail for logs, not user-facing copy.
  final String? message;

  @override
  String toString() => 'AppFailure(${kind.name}, $message)';
}
