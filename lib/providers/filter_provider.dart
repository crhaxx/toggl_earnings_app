import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/date_filter.dart';

final dateFilterProvider =
    StateNotifierProvider<DateFilterNotifier, DateFilter>((ref) {
  return DateFilterNotifier();
});

class DateFilterNotifier extends StateNotifier<DateFilter> {
  DateFilterNotifier() : super(DateFilter.currentMonth());

  void setCurrentMonth() => state = DateFilter.currentMonth();

  void setLastMonth() => state = DateFilter.lastMonth();

  void setAllTime() => state = DateFilter.allTime();

  void setCustomMonth(int year, int month) {
    state = DateFilter.customMonth(year, month);
  }

  void setType(DateFilterType type) {
    switch (type) {
      case DateFilterType.currentMonth:
        setCurrentMonth();
      case DateFilterType.lastMonth:
        setLastMonth();
      case DateFilterType.allTime:
        setAllTime();
      case DateFilterType.customMonth:
        final now = DateTime.now();
        final existing = state;
        setCustomMonth(
          existing.customYear ?? now.year,
          existing.customMonth ?? now.month,
        );
    }
  }
}
