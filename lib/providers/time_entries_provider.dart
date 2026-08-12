import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/earnings_summary.dart';
import '../models/time_entry.dart';
import '../services/toggl_api_service.dart';
import 'filter_provider.dart';
import 'settings_provider.dart';

final togglApiServiceProvider = Provider<TogglApiService>((ref) {
  final service = TogglApiService();
  ref.onDispose(service.dispose);
  return service;
});

/// Explicit load state so the API is only called after the user taps "Load".
sealed class TimeEntriesState {
  const TimeEntriesState();
}

class TimeEntriesIdle extends TimeEntriesState {
  const TimeEntriesIdle();
}

class TimeEntriesLoading extends TimeEntriesState {
  const TimeEntriesLoading();
}

class TimeEntriesData extends TimeEntriesState {
  const TimeEntriesData(this.entries);

  final List<TimeEntry> entries;
}

class TimeEntriesError extends TimeEntriesState {
  const TimeEntriesError(this.error);

  final Object error;
}

final timeEntriesProvider =
    StateNotifierProvider<TimeEntriesNotifier, TimeEntriesState>((ref) {
  final notifier = TimeEntriesNotifier(ref);

  // Changing the period clears results — user must load again.
  ref.listen(dateFilterProvider, (previous, next) {
    if (previous != null && previous != next) {
      notifier.resetToIdle();
    }
  });

  return notifier;
});

class TimeEntriesNotifier extends StateNotifier<TimeEntriesState> {
  TimeEntriesNotifier(this._ref) : super(const TimeEntriesIdle());

  final Ref _ref;

  void resetToIdle() {
    state = const TimeEntriesIdle();
  }

  Future<void> load() async {
    final settings = _ref.read(settingsProvider).valueOrNull;
    if (settings == null || !settings.isConfigured) {
      state = const TimeEntriesData([]);
      return;
    }

    state = const TimeEntriesLoading();

    try {
      final filter = _ref.read(dateFilterProvider);
      final api = _ref.read(togglApiServiceProvider);
      final entries = await api.fetchTimeEntries(
        apiToken: settings.apiToken,
        startDate: filter.start,
        endDate: filter.end,
      );
      state = TimeEntriesData(entries);
    } catch (error) {
      state = TimeEntriesError(error);
    }
  }

  /// Alias used by pull-to-refresh / retry.
  Future<void> refresh() => load();
}

final earningsSummaryProvider = Provider<EarningsSummary>((ref) {
  final state = ref.watch(timeEntriesProvider);
  final entries = switch (state) {
    TimeEntriesData(:final entries) => entries,
    _ => <TimeEntry>[],
  };
  final settings = ref.watch(settingsProvider).valueOrNull;
  final rate = settings?.hourlyRate ?? 0;
  return EarningsSummary.fromEntries(entries, rate);
});

/// Groups entries by calendar day (newest first).
final groupedEntriesProvider = Provider<Map<DateTime, List<TimeEntry>>>((ref) {
  final state = ref.watch(timeEntriesProvider);
  final entries = switch (state) {
    TimeEntriesData(:final entries) => entries,
    _ => <TimeEntry>[],
  };
  final map = <DateTime, List<TimeEntry>>{};

  for (final entry in entries) {
    final day = DateTime(entry.start.year, entry.start.month, entry.start.day);
    map.putIfAbsent(day, () => []).add(entry);
  }

  final sortedKeys = map.keys.toList()..sort((a, b) => b.compareTo(a));
  return {for (final key in sortedKeys) key: map[key]!};
});
