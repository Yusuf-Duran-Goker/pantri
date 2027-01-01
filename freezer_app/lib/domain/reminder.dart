import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/wording.dart';

typedef ReminderText = ({String title, String body});

/// What the weekly reminder says about [items], which come with the food to
/// eat first on top. Null when there is nothing to eat.
ReminderText? reminderText(Iterable<FrozenItem> items) {
  final byName = <String, String>{};
  for (final item in items) {
    byName.putIfAbsent(item.name.toLowerCase(), () => item.name);
  }
  return switch (byName.values.toList()) {
    [] => null,
    [final only] => (
      title: 'Eat this one this week',
      body: 'Next up: ${inSentence(only)}.',
    ),
    [final first, final second, ...] => (
      title: 'Eat these this week',
      body: '$first and ${inSentence(second)} are next.',
    ),
  };
}

/// The first Sunday 5 PM after [now], on the same clock as [now].
DateTime nextReminder(DateTime now) {
  final days = DateTime.sunday - now.weekday;
  final sunday = DateTime(now.year, now.month, now.day + days, 17);
  return sunday.isAfter(now)
      ? sunday
      : DateTime(now.year, now.month, now.day + days + 7, 17);
}
