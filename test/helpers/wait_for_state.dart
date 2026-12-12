import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Waits until [provider] has a state of type [T] that passes [where].
Future<T> waitForState<T>(
  ProviderContainer container,
  ProviderListenable<Object?> provider, {
  bool Function(T state)? where,
}) async {
  final result = Completer<T>();
  final subscription = container.listen(provider, (_, state) {
    if (!result.isCompleted && state is T && (where?.call(state) ?? true)) {
      result.complete(state);
    }
  }, fireImmediately: true);
  try {
    return await result.future.timeout(const Duration(seconds: 5));
  } finally {
    subscription.close();
  }
}
