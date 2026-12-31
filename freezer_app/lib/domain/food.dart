/// How long foods stay at their best in the freezer.
///
/// Source: https://www.foodsafety.gov/food-safety-charts/cold-food-storage-charts
/// (read on 2026-12-31). The times are about quality, not safety: the app says
/// "past its best", never "spoiled".
library;

/// The drawing shown for a food.
enum FoodArt { chicken, beef, steak, soup, pizza, box }

enum Food {
  // The order matters: a typed name takes the first food that matches it, so
  // prepared dishes come before the raw meat they are named after
  // ("chicken soup", "pulled pork", "turkey sausage").
  soup(
    'Soup',
    FoodArt.soup,
    3,
    (2, 3),
    [
      'soup', 'stew', 'chili', 'broth', 'stock', 'gumbo', 'chowder', //
    ],
  ),
  pizza('Pizza', FoodArt.pizza, 2, (1, 2), ['pizza']),
  nuggets(
    'Chicken nuggets',
    FoodArt.chicken,
    3,
    (1, 3),
    [
      'nugget', 'chicken patty', 'chicken patties', 'chicken tender', //
    ],
  ),
  leftovers(
    'Leftovers',
    FoodArt.box,
    3,
    (2, 6),
    [
      'leftover', 'pulled', 'cooked', 'casserole', 'lasagna', 'curry', //
      'meatloaf', 'meatball', 'pot pie',
    ],
  ),
  quiche('Quiche', FoodArt.box, 3, (2, 3), ['quiche']),
  bacon('Bacon', FoodArt.steak, 1, (1, 1), ['bacon', 'prosciutto']),
  sausage(
    'Sausage',
    FoodArt.beef,
    2,
    (1, 2),
    [
      'sausage', 'bratwurst', 'brat', 'hot dog', 'hotdog', 'deli', //
    ],
  ),
  ham('Ham', FoodArt.steak, 2, (1, 2), ['ham']),
  groundMeat(
    'Ground beef',
    FoodArt.beef,
    4,
    (3, 4),
    [
      'ground', 'minced', 'mince', 'hamburger', 'burger', //
    ],
  ),
  wholeBird(
    'Whole chicken',
    FoodArt.chicken,
    12,
    (12, 12),
    [
      'whole chicken', 'whole turkey', //
    ],
  ),
  chicken(
    'Chicken',
    FoodArt.chicken,
    9,
    (9, 9),
    [
      'chicken', 'turkey', 'drumstick', 'thigh', 'wing', //
    ],
  ),
  fattyFish(
    'Salmon',
    FoodArt.box,
    3,
    (2, 3),
    [
      'salmon', 'tuna', 'mackerel', 'catfish', 'bluefish', 'mullet', //
    ],
  ),
  leanFish(
    'White fish',
    FoodArt.box,
    6,
    (4, 8),
    [
      'cod', 'haddock', 'halibut', 'flounder', 'sole', 'pollock', //
      'perch', 'rockfish',
    ],
  ),
  // The kind of fish is unknown, so it gets the shorter time.
  fish('Fish', FoodArt.box, 3, (2, 3), ['fish']),
  shrimp(
    'Shrimp',
    FoodArt.box,
    12,
    (6, 18),
    [
      'shrimp', 'prawn', 'crayfish', 'squid', //
    ],
  ),
  shellfish(
    'Shellfish',
    FoodArt.box,
    3,
    (2, 4),
    [
      'crab', 'lobster', 'clam', 'mussel', 'oyster', 'scallop', //
    ],
  ),
  steak(
    'Steak',
    FoodArt.steak,
    12,
    (4, 12),
    [
      'steak', 'roast', 'chop', 'brisket', 'rib', //
      'beef', 'pork', 'lamb', 'veal',
    ],
  ),

  /// Anything the table does not cover, such as bread or vegetables. The time
  /// is our own cautious default, not from the source.
  other('Other', FoodArt.box, 3, null, []);

  const Food(this.label, this.art, this.months, this.sourceMonths, this.words);

  /// English name shown on a quick-add tile.
  final String label;
  final FoodArt art;

  /// Months at its best, used to fill in the best-by date.
  final int months;

  /// The range in the source, shortest to longest. Null when it has none.
  final (int, int)? sourceMonths;

  /// Words, singular, that point a typed name at this food.
  final List<String> words;

  /// The tiles of the quick-add screen, in order.
  static const quickAdd = [chicken, groundMeat, steak, soup, pizza, leftovers];

  /// The food a typed [name] most likely is.
  static Food fromName(String name) {
    final text = name.toLowerCase();
    return values.firstWhere(
      (food) => food.words.any(
        (word) => RegExp('\\b${RegExp.escape(word)}(s|es)?\\b').hasMatch(text),
      ),
      orElse: () => other,
    );
  }
}
