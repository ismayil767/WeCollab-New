import 'package:intl/intl.dart';

final _dayMonth = DateFormat('d MMM');
final _dayMonthYear = DateFormat('d MMM yyyy');
final _weekdayLong = DateFormat('EEEE d MMMM');
final _time = DateFormat('HH:mm');
final _weekdayShort = DateFormat('EEE');

abstract final class Fmt {
  /// 18 400 -> "18.4k", 1 240 000 -> "1.2M"
  static String compact(num n) {
    if (n >= 1000000) {
      final v = n / 1000000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1)}M';
    }
    if (n >= 1000) {
      final v = n / 1000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1)}k';
    }
    return '$n';
  }

  static String number(num n) => NumberFormat.decimalPattern().format(n);

  static String money(num n) => '₼${NumberFormat.decimalPattern().format(n)}';

  static String percent(num n) => '${n.toStringAsFixed(1)}%';

  static String date(DateTime d) => _dayMonth.format(d);
  static String dateYear(DateTime d) => _dayMonthYear.format(d);
  static String time(DateTime d) => _time.format(d);
  static String weekday(DateTime d) => _weekdayShort.format(d);
  static String longDate(DateTime d) => _weekdayLong.format(d);

  /// "Thu 18 Dec · 15:30"
  static String slot(DateTime d) =>
      '${_weekdayShort.format(d)} ${_dayMonth.format(d)} · ${_time.format(d)}';

  /// "in 3 days", "2 hours ago", "today"
  static String relative(DateTime d) {
    final now = DateTime.now();
    final diff = d.difference(now);
    final mins = diff.inMinutes;
    if (mins.abs() < 60) {
      if (mins.abs() < 2) return 'just now';
      return mins > 0 ? 'in $mins min' : '${-mins} min ago';
    }
    final hours = diff.inHours;
    if (hours.abs() < 24) {
      final h = hours.abs();
      return hours > 0 ? 'in $h ${_plural(h, 'hour')}' : '$h ${_plural(h, 'hour')} ago';
    }
    final days = diff.inDays;
    final dd = days.abs();
    if (dd < 30) {
      if (dd == 0) return 'today';
      if (days == 1) return 'tomorrow';
      if (days == -1) return 'yesterday';
      return days > 0 ? 'in $dd days' : '$dd days ago';
    }
    return _dayMonthYear.format(d);
  }

  /// "4 days left" for a deadline, or "Closed" once it has passed.
  static String countdown(DateTime deadline) {
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) return 'Closed';
    if (diff.inDays >= 1) {
      return '${diff.inDays} ${_plural(diff.inDays, 'day')} left';
    }
    if (diff.inHours >= 1) {
      return '${diff.inHours} ${_plural(diff.inHours, 'hour')} left';
    }
    return 'Closing soon';
  }

  static String _plural(int n, String word) => n == 1 ? word : '${word}s';
}
