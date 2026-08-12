import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/time_entries_provider.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/summary_card.dart';
import '../widgets/time_entries_list.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  var _setupPromptShown = false;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    ref.listen<AsyncValue<AppSettings>>(settingsProvider, (previous, next) {
      next.whenData((settings) {
        if (!_setupPromptShown && !settings.isConfigured) {
          _setupPromptShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) showInitialSetup(context);
          });
        }
      });
    });

    final entriesState = ref.watch(timeEntriesProvider);
    final canLoad = settingsAsync.valueOrNull?.isConfigured == true &&
        entriesState is! TimeEntriesLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Toggl Earnings'),
        actions: [
          IconButton(
            tooltip: 'Load data',
            onPressed: canLoad
                ? () => ref.read(timeEntriesProvider.notifier).load()
                : null,
            icon: const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.read(settingsProvider.notifier).load(),
        ),
        data: (settings) {
          if (!settings.isConfigured) {
            return EmptyState(
              title: 'App is not set up',
              message:
                  'Enter your Toggl API token and hourly rate to see earnings.',
              icon: Icons.tune_rounded,
              actionLabel: 'Open settings',
              onAction: () => showInitialSetup(context),
            );
          }
          return _ConfiguredHome(settings: settings);
        },
      ),
    );
  }
}

class _ConfiguredHome extends ConsumerWidget {
  const _ConfiguredHome({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesState = ref.watch(timeEntriesProvider);
    final summary = ref.watch(earningsSummaryProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: [
              const FilterBar(),
              const SizedBox(height: 12),
              SummaryCard(
                summary: summary,
                currencyCode: settings.currencyCode,
                hourlyRate: settings.hourlyRate,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: entriesState is TimeEntriesLoading
                      ? null
                      : () => ref.read(timeEntriesProvider.notifier).load(),
                  icon: entriesState is TimeEntriesLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_download_outlined),
                  label: Text(
                    entriesState is TimeEntriesLoading
                        ? 'Loading…'
                        : entriesState is TimeEntriesData
                            ? 'Reload'
                            : 'Load data',
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Rate ${Formatters.currency(settings.hourlyRate, settings.currencyCode)}/h'
                  ' · ${summary.entryCount} entries',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _EntriesBody(settings: settings)),
      ],
    );
  }
}

class _EntriesBody extends ConsumerWidget {
  const _EntriesBody({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(timeEntriesProvider);
    final groupedEntries = ref.watch(groupedEntriesProvider);

    return switch (state) {
      TimeEntriesIdle() => _ScrollableState(
          child: EmptyState(
            title: 'Data not loaded yet',
            message:
                'Pick a period and tap “Load data”. '
                'The API is called only when you ask.',
            icon: Icons.touch_app_outlined,
            actionLabel: 'Load data',
            onAction: () => ref.read(timeEntriesProvider.notifier).load(),
          ),
        ),
      TimeEntriesLoading() => const LoadingSkeleton(),
      TimeEntriesError(:final error) => _ScrollableState(
          child: ErrorState(
            error: error,
            onRetry: () => ref.read(timeEntriesProvider.notifier).load(),
          ),
        ),
      TimeEntriesData(:final entries) when entries.isEmpty => RefreshIndicator(
          onRefresh: () => ref.read(timeEntriesProvider.notifier).load(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 80),
              EmptyState(
                title: 'No time entries for this period',
                message:
                    'No time entries were found for the selected period.',
              ),
            ],
          ),
        ),
      TimeEntriesData() => RefreshIndicator(
          onRefresh: () => ref.read(timeEntriesProvider.notifier).load(),
          child: TimeEntriesList(
            grouped: groupedEntries,
            hourlyRate: settings.hourlyRate,
            currencyCode: settings.currencyCode,
          ),
        ),
    };
  }
}

class _ScrollableState extends StatelessWidget {
  const _ScrollableState({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        );
      },
    );
  }
}
