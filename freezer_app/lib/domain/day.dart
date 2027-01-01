/// Calendar days, stored as UTC midnight.
///
/// Best-by dates are days, not moments. Keeping them in UTC means a day is
/// always 24 hours, so counting days stays right when the clocks change.
library;

/// The calendar day [moment] falls on, in its own time zone.
DateTime dayOf(DateTime moment) =>
    DateTime.utc(moment.year, moment.month, moment.day);

/// [day] moved by whole months. A day the target month lacks becomes that
/// month's last day: Dec 31 plus 9 months is Sep 30.
DateTime addMonths(DateTime day, int months) {
  final lastDay = DateTime.utc(day.year, day.month + months + 1, 0);
  return day.day >= lastDay.day
      ? lastDay
      : DateTime.utc(lastDay.year, lastDay.month, day.day);
}

/// Whole days from [today] to [day]; negative once [day] has passed.
int daysBetween(DateTime today, DateTime day) =>
    dayOf(day).difference(dayOf(today)).inDays;
