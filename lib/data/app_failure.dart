/// Every error a repository can report. Sealed: a `switch` must handle all.
sealed class AppFailure implements Exception {
  const AppFailure();
}

/// There is no connection, or it is too slow.
class OfflineFailure extends AppFailure {
  const OfflineFailure();
}

/// The server answered with an error or with data we cannot read.
class ServerFailure extends AppFailure {
  const ServerFailure();
}

/// The artwork does not exist.
class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

/// Anything we did not expect.
class UnknownFailure extends AppFailure {
  const UnknownFailure();
}
