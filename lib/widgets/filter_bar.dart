import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/date_filter.dart';
import '../providers/filter_provider.dart';

class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(dateFilterProvider);
    final notifier = ref.read(dateFilterProvider.notifier);

    Future<void> select(DateFilterType type) async {
      if (type == DateFilterType.customMonth) {
        final picked = await _pickMonthYear(context, filter);
        if (picked != null) {
          notifier.setCustomMonth(picked.year, picked.month);
        }
        return;
      }
      notifier.setType(type);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Current month'),
              selected: filter.type == DateFilterType.currentMonth,
              onSelected: (_) => select(DateFilterType.currentMonth),
            ),
            ChoiceChip(
              label: const Text('Last month'),
              selected: filter.type == DateFilterType.lastMonth,
              onSelected: (_) => select(DateFilterType.lastMonth),
            ),
            ChoiceChip(
              label: Text(
                filter.type == DateFilterType.customMonth
                    ? DateFormat('MMMM yyyy', 'en').format(filter.start)
                    : 'Custom month',
              ),
              selected: filter.type == DateFilterType.customMonth,
              onSelected: (_) => select(DateFilterType.customMonth),
            ),
            ChoiceChip(
              label: const Text('All Time'),
              selected: filter.type == DateFilterType.allTime,
              onSelected: (_) => select(DateFilterType.allTime),
            ),
          ],
        ),
      ],
    );
  }

  Future<DateTime?> _pickMonthYear(BuildContext context, DateFilter filter) {
    final now = DateTime.now();
    final initial = DateTime(
      filter.customYear ?? filter.start.year,
      filter.customMonth ?? filter.start.month,
    );

    return showDialog<DateTime>(
      context: context,
      builder: (context) => _MonthYearPickerDialog(
        initial: initial,
        firstDate: DateTime(now.year - 10, 1),
        lastDate: DateTime(now.year, now.month),
      ),
    );
  }
}

class _MonthYearPickerDialog extends StatefulWidget {
  const _MonthYearPickerDialog({
    required this.initial,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initial;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<_MonthYearPickerDialog> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    _year = widget.initial.year;
    _month = widget.initial.month;
  }

  List<int> get _years {
    return [
      for (var y = widget.lastDate.year; y >= widget.firstDate.year; y--) y,
    ];
  }

  List<int> get _months {
    final months = <int>[];
    for (var m = 1; m <= 12; m++) {
      final candidate = DateTime(_year, m);
      if (!candidate.isBefore(DateTime(widget.firstDate.year, widget.firstDate.month)) &&
          !candidate.isAfter(DateTime(widget.lastDate.year, widget.lastDate.month))) {
        months.add(m);
      }
    }
    return months;
  }

  void _setYear(int year) {
    setState(() {
      _year = year;
      final months = _months;
      if (months.isNotEmpty && !months.contains(_month)) {
        _month = months.last;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final months = _months;
    final selectedMonth =
        months.contains(_month) ? _month : months.firstOrNull;
    final monthNames = DateFormat.MMMM('en');

    return AlertDialog(
      title: const Text('Select month and year'),
      content: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              key: ValueKey('month-$_year-$selectedMonth'),
              initialValue: selectedMonth,
              decoration: const InputDecoration(labelText: 'Month'),
              items: months
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(monthNames.format(DateTime(2000, m))),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _month = value);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<int>(
              key: ValueKey('year-$_year'),
              initialValue: _year,
              decoration: const InputDecoration(labelText: 'Year'),
              items: _years
                  .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                  .toList(),
              onChanged: (value) {
                if (value != null) _setYear(value);
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
