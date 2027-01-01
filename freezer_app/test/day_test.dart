import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/domain/day.dart';

void main() {
  test('months end on the last day a shorter month has', () {
    final newYearsEve = DateTime.utc(2026, 12, 31);
    expect(addMonths(newYearsEve, 9), DateTime.utc(2027, 9, 30));
    expect(addMonths(newYearsEve, 2), DateTime.utc(2027, 2, 28));
    expect(addMonths(newYearsEve, 14), DateTime.utc(2028, 2, 29));
  });

  test('months keep the day when the month has it', () {
    expect(addMonths(DateTime.utc(2027, 2, 28), 1), DateTime.utc(2027, 3, 28));
    expect(
      addMonths(DateTime.utc(2027, 3, 15), -3),
      DateTime.utc(2026, 12, 15),
    );
  });

  test('tomorrow is one day away, however late it is', () {
    final lateTonight = DateTime(2027, 1, 4, 23, 59);
    expect(daysBetween(lateTonight, DateTime.utc(2027, 1, 5)), 1);
    expect(daysBetween(lateTonight, DateTime.utc(2027, 1, 4)), 0);
    expect(daysBetween(lateTonight, DateTime.utc(2027, 1, 3)), -1);
  });

  // US clocks go forward on 2027-03-14 and back on 2027-11-07. This run is
  // only a real check with TZ=America/New_York, see the README.
  test('a clock change does not lose or add a day', () {
    expect(daysBetween(DateTime(2027, 3, 13), DateTime(2027, 3, 15)), 2);
    expect(daysBetween(DateTime(2027, 11, 6), DateTime(2027, 11, 8)), 2);
  });
}
