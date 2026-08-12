import 'package:flutter/material.dart';

import '../models/earnings_summary.dart';
import '../utils/formatters.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.summary,
    required this.currencyCode,
    required this.hourlyRate,
  });

  final EarningsSummary summary;
  final String currencyCode;
  final double hourlyRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Period overview',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _MetricRow(
              icon: Icons.schedule_rounded,
              label: 'Time tracked',
              primary: Formatters.durationHhMm(summary.totalSeconds),
              secondary: Formatters.durationDecimalHours(summary.totalHours),
            ),
            const SizedBox(height: 14),
            _MetricRow(
              icon: Icons.payments_outlined,
              label: 'Total earnings',
              primary: Formatters.currency(summary.totalEarnings, currencyCode),
              secondary:
                  '${Formatters.currency(hourlyRate, currencyCode)} / h',
            ),
            const SizedBox(height: 14),
            _MetricRow(
              icon: Icons.trending_up_rounded,
              label: 'Average / day',
              primary: Formatters.currency(
                summary.averageDailyEarnings,
                currencyCode,
              ),
              secondary: summary.dayCount == 1
                  ? '1 day with activity'
                  : '${summary.dayCount} days with activity',
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.label,
    required this.primary,
    required this.secondary,
  });

  final IconData icon;
  final String label;
  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onContainer = theme.colorScheme.onPrimaryContainer;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: onContainer.withValues(alpha: 0.85)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: onContainer.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                primary,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: onContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                secondary,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: onContainer.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
