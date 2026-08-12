import 'package:flutter/material.dart';

import '../models/time_entry.dart';
import '../utils/formatters.dart';

class TimeEntryTile extends StatelessWidget {
  const TimeEntryTile({
    super.key,
    required this.entry,
    required this.hourlyRate,
    required this.currencyCode,
  });

  final TimeEntry entry;
  final double hourlyRate;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = entry.durationHours * hourlyRate;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(
        entry.description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${Formatters.clockRange(entry.start, entry.stop)}'
              '  ·  ${Formatters.durationHhMm(entry.durationSeconds)}'
              ' (${Formatters.durationDecimalHours(entry.durationHours)})',
              style: theme.textTheme.bodySmall,
            ),
            if (entry.tags.isNotEmpty || entry.billable) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (entry.billable)
                    Chip(
                      label: const Text('Billable'),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                      labelStyle: theme.textTheme.labelSmall,
                      backgroundColor:
                          theme.colorScheme.tertiaryContainer.withValues(alpha: 0.7),
                    ),
                  ...entry.tags.map(
                    (tag) => Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                      labelStyle: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      trailing: Text(
        Formatters.currency(amount, currencyCode),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
        ),
      ),
      isThreeLine: entry.tags.isNotEmpty || entry.billable,
    );
  }
}
