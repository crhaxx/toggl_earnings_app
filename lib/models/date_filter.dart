enum DateFilterType {
  currentMonth,
  lastMonth,
  customMonth,
  allTime,
}

class DateFilter {
  const DateFilter({
    required this.type,
    required this.start,
    required this.end,
    this.customYear,
    this.customMonth,
  });

  final DateFilterType type;
  final DateTime start;
  final DateTime end;
  final int? customYear;
  final int? customMonth;

  factory DateFilter.currentMonth([DateTime? now]) {
    final n = now ?? DateTime.now();
    final start = DateTime(n.year, n.month, 1);
    final end = DateTime(n.year, n.month, n.day, 23, 59, 59);
    return DateFilter(
      type: DateFilterType.currentMonth,
      start: start,
      end: end,
    );
  }

  factory DateFilter.lastMonth([DateTime? now]) {
    final n = now ?? DateTime.now();
    final firstOfThisMonth = DateTime(n.year, n.month, 1);
    final lastMonthEnd = firstOfThisMonth.subtract(const Duration(seconds: 1));
    final start = DateTime(lastMonthEnd.year, lastMonthEnd.month, 1);
    final end = DateTime(
      lastMonthEnd.year,
      lastMonthEnd.month,
      lastMonthEnd.day,
      23,
      59,
      59,
    );
    return DateFilter(
      type: DateFilterType.lastMonth,
      start: start,
      end: end,
    );
  }

  factory DateFilter.customMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return DateFilter(
      type: DateFilterType.customMonth,
      start: start,
      end: end,
      customYear: year,
      customMonth: month,
    );
  }

  /// Full history window (Reports API; fetched in yearly chunks).
  factory DateFilter.allTime([DateTime? now]) {
    final n = now ?? DateTime.now();
    // Far enough back to cover real "all time" for typical freelancers.
    final start = DateTime(n.year - 5, 1, 1);
    final end = DateTime(n.year, n.month, n.day, 23, 59, 59);
    return DateFilter(
      type: DateFilterType.allTime,
      start: start,
      end: end,
    );
  }

  String get label {
    switch (type) {
      case DateFilterType.currentMonth:
        return 'Current month';
      case DateFilterType.lastMonth:
        return 'Last month';
      case DateFilterType.customMonth:
        return 'Custom month';
      case DateFilterType.allTime:
        return 'All Time';
    }
  }
}
