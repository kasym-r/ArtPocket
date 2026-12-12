import 'package:artpocket/data/app_failure.dart';

/// A friendly sentence for a full-screen error. The `switch` is exhaustive:
/// a new kind of [AppFailure] does not compile until it has a message here.
String failureMessage(AppFailure failure) => switch (failure) {
  OfflineFailure() => "You're offline. Connect to load the collection.",
  ServerFailure() => "The museum isn't answering right now. Try again soon.",
  NotFoundFailure() => 'This artwork is no longer in the collection.',
  UnknownFailure() => 'Something went wrong. Try again.',
};

/// A short note shown above old data when a refresh failed.
String staleDataMessage(AppFailure failure) => switch (failure) {
  OfflineFailure() => 'Offline. Showing saved artworks.',
  ServerFailure() ||
  NotFoundFailure() ||
  UnknownFailure() => "Couldn't refresh. Showing saved artworks.",
};

/// Errors from a stream or a provider are typed as [Object]. Our own
/// failures pass through; anything else becomes [UnknownFailure], so a raw
/// exception never reaches the screen.
AppFailure toFailure(Object error) =>
    error is AppFailure ? error : const UnknownFailure();
