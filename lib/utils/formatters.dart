import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _time = DateFormat('HH:mm');
  static final _dayFull = DateFormat('MMMM d, yyyy', 'en');
  static final _monthYear = DateFormat('MMMM yyyy', 'en');

  /// Formats seconds as `HH:mm` (total hours can exceed 24).
  static String durationHhMm(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = safe ~/ 3600;
    final minutes = (safe % 3600) ~/ 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  /// Decimal hours, e.g. `12.5 h`.
  static String durationDecimalHours(double hours) {
    return '${hours.toStringAsFixed(1)} h';
  }

  static String clockRange(DateTime start, DateTime? stop) {
    final from = _time.format(start);
    final to = stop != null ? _time.format(stop) : '…';
    return '$from–$to';
  }

  static String currency(double amount, String currencyCode) {
    final format = NumberFormat.currency(
      locale: 'en_US',
      symbol: _symbolFor(currencyCode),
      decimalDigits: amount == amount.roundToDouble() ? 0 : 2,
    );
    return format.format(amount);
  }

  static String dayHeader(DateTime date, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return _dayFull.format(day);
  }

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String _symbolFor(String code) {
    switch (code.toUpperCase()) {
      case 'CZK':
        return 'Kč';
      case 'EUR':
        return '€';
      case 'USD':
        return '\$';
      default:
        return code;
    }
  }
}
