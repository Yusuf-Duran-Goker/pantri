import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/domain/wording.dart';

void main() {
  test('names fit inside a sentence', () {
    expect(inSentence('Beef chili'), 'beef chili');
    expect(inSentence('BBQ ribs'), 'BBQ ribs');
    expect(inSentence('A'), 'a');
  });

  test('time left reads naturally', () {
    expect(timeLeft(1), '1 day');
    expect(timeLeft(59), '59 days');
    expect(timeLeft(60), '2 months');
    expect(bestFor(4), 'At its best for 4 days');
    expect(bestFor(0), 'Best used now');
    expect(bestFor(-20), 'Best used now');
  });
}
