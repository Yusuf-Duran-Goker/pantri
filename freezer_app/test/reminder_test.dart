import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/reminder.dart';

void main() {
  List<FrozenItem> foods(List<String> names) => [
    for (final name in names)
      FrozenItem(
        id: name,
        freezerId: 'kitchen',
        name: name,
        food: Food.other,
        packs: 1,
        frozenOn: DateTime.utc(2027),
        bestBy: DateTime.utc(2027, 4),
      ),
  ];

  test('names the first two different foods', () {
    expect(
      reminderText(foods(['Beef chili', 'beef chili', 'BBQ ribs', 'Soup'])),
      (title: 'Eat these this week', body: 'Beef chili and BBQ ribs are next.'),
    );
    expect(
      reminderText(foods(['Soup', 'Pizza', 'soup']))?.body,
      'Soup and pizza are next.',
    );
    expect(reminderText(foods(['Meatballs']))?.body, 'Next up: meatballs.');
    expect(reminderText([]), isNull);
  });

  test('comes on the next Sunday at 5 PM', () {
    final sunday = DateTime(2027, 1, 3, 17);
    expect(nextReminder(DateTime(2027, 1, 1, 20)), sunday);
    expect(nextReminder(DateTime(2027, 1, 3, 16, 59)), sunday);
    expect(nextReminder(sunday), DateTime(2027, 1, 10, 17));
    // The clocks change on March 14 in the US; 5 PM stays 5 PM.
    expect(nextReminder(DateTime(2027, 3, 13)), DateTime(2027, 3, 14, 17));
  });
}
