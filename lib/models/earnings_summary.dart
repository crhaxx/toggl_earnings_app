import 'time_entry.dart';

class EarningsSummary {
  const EarningsSummary({
    required this.totalSeconds,
    required this.totalEarnings,
    required this.averageDailyEarnings,
    required this.dayCount,
    required this.entryCount,
  });

  final int totalSeconds;
  final double totalEarnings;
  final double averageDailyEarnings;
  final int dayCount;
  final int entryCount;

  double get totalHours => totalSeconds / 3600.0;

  factory EarningsSummary.fromEntries(
    List<TimeEntry> entries,
    double hourlyRate,
  ) {
    if (entries.isEmpty) {
      return const EarningsSummary(
        totalSeconds: 0,
        totalEarnings: 0,
        averageDailyEarnings: 0,
        dayCount: 0,
        entryCount: 0,
      );
    }

    final totalSeconds =
        entries.fold<int>(0, (sum, e) => sum + e.durationSeconds);
    final totalHours = totalSeconds / 3600.0;
    final totalEarnings = totalHours * hourlyRate;

    final uniqueDays = entries
        .map((e) => DateTime(e.start.year, e.start.month, e.start.day))
        .toSet();
    final dayCount = uniqueDays.length;
    final averageDaily =
        dayCount > 0 ? totalEarnings / dayCount : 0.0;

    return EarningsSummary(
      totalSeconds: totalSeconds,
      totalEarnings: totalEarnings,
      averageDailyEarnings: averageDaily,
      dayCount: dayCount,
      entryCount: entries.length,
    );
  }
}
