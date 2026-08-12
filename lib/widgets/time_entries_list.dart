import 'package:flutter/material.dart';

import '../models/time_entry.dart';
import '../utils/formatters.dart';
import 'time_entry_tile.dart';

class TimeEntriesList extends StatelessWidget {
  const TimeEntriesList({
    super.key,
    required this.grouped,
    required this.hourlyRate,
    required this.currencyCode,
  });

  final Map<DateTime, List<TimeEntry>> grouped;
  final double hourlyRate;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final entries = grouped[day]!;
        final daySeconds =
            entries.fold<int>(0, (sum, e) => sum + e.durationSeconds);
        final dayEarnings = (daySeconds / 3600.0) * hourlyRate;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Formatters.dayHeader(day),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${Formatters.durationHhMm(daySeconds)}'
                    ' · ${Formatters.currency(dayEarnings, currencyCode)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              elevation: 0,
              color: theme.colorScheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    TimeEntryTile(
                      entry: entries[i],
                      hourlyRate: hourlyRate,
                      currencyCode: currencyCode,
                    ),
                    if (i < entries.length - 1)
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.4),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
