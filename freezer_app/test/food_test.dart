import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/domain/food.dart';

void main() {
  const typed = {
    'Chicken thighs': Food.chicken,
    'Whole chicken': Food.wholeBird,
    'chicken soup': Food.soup,
    'Chicken nuggets': Food.nuggets,
    'BEEF CHILI': Food.soup,
    'Pulled pork': Food.leftovers,
    'Ground turkey': Food.groundMeat,
    'Hamburgers': Food.groundMeat,
    'Turkey sausage': Food.sausage,
    'Pork chops': Food.steak,
    'Salmon': Food.fattyFish,
    'Cod fillets': Food.leanFish,
    'Fish sticks': Food.fish,
    'Bread': Food.other,
    // Words inside other words do not count.
    'Graham crackers': Food.other,
    'Avocado': Food.other,
  };
  typed.forEach((name, food) {
    test('"$name" is ${food.name}', () => expect(Food.fromName(name), food));
  });

  test('every time lies within the range of the source', () {
    for (final food in Food.values) {
      final range = food.sourceMonths;
      if (range == null) continue;
      expect(
        food.months,
        inInclusiveRange(range.$1, range.$2),
        reason: food.name,
      );
    }
  });

  test('every tile, typed by hand, is the same food', () {
    for (final food in Food.quickAdd) {
      expect(Food.fromName(food.label), food);
    }
  });
}
