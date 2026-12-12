import 'package:workmanager/workmanager.dart';

const _dailyTaskName = 'daily_pick';
const _runNowTaskName = 'daily_pick_now';
const _period = Duration(hours: 24);

/// Controls the background task. Tests replace it with a mock.
abstract interface class DailyPickScheduler {
  /// Schedules the daily task. Does nothing if it is already scheduled.
  Future<void> ensureScheduled({required bool wifiOnly});

  /// Replaces the daily task, e.g. after the Wi-Fi setting changed.
  Future<void> reschedule({required bool wifiOnly});

  /// Stops the daily task.
  Future<void> cancel();

  /// Runs the task once, as soon as there is a network.
  Future<void> runNow();
}

class WorkmanagerDailyPickScheduler implements DailyPickScheduler {
  final _workmanager = Workmanager();

  @override
  Future<void> ensureScheduled({required bool wifiOnly}) =>
      _schedule(wifiOnly, ExistingPeriodicWorkPolicy.keep);

  @override
  Future<void> reschedule({required bool wifiOnly}) =>
      _schedule(wifiOnly, ExistingPeriodicWorkPolicy.update);

  @override
  Future<void> cancel() => _workmanager.cancelByUniqueName(_dailyTaskName);

  @override
  Future<void> runNow() => _workmanager.registerOneOffTask(
    _runNowTaskName,
    _runNowTaskName,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );

  Future<void> _schedule(bool wifiOnly, ExistingPeriodicWorkPolicy policy) =>
      _workmanager.registerPeriodicTask(
        _dailyTaskName,
        _dailyTaskName,
        frequency: _period,
        // Android waits until the constraint is met. Unmetered means Wi-Fi.
        constraints: Constraints(
          networkType: wifiOnly ? NetworkType.unmetered : NetworkType.connected,
        ),
        existingWorkPolicy: policy,
      );
}
