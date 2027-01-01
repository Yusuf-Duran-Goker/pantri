import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/ui/buttons.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The source of every best-by date, and where the app picks its own.
class DatesScreen extends StatelessWidget {
  const DatesScreen({super.key});

  static String _range((int, int) months) => switch (months) {
    (1, 1) => '1 month',
    (final from, final to) when from == to => '$to months',
    (final from, final to) => '$from to $to months',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenTitle('Where the dates come from'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                24 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              children: [
                const Text(
                  'The freezer times are from the Cold Food Storage Chart on '
                  'FoodSafety.gov. They are about taste: food that stays '
                  'frozen stays safe for longer.',
                ),
                const SizedBox(height: 16),
                for (final food in Food.values)
                  if (food.sourceMonths case final months?)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        spacing: 12,
                        children: [
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              color: Palette.lemon,
                              borderRadius: BorderRadius.all(
                                Radius.circular(16),
                              ),
                            ),
                            child: SizedBox.square(
                              dimension: 52,
                              child: Center(
                                child: FoodIcon(food.art, size: 38),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(food.label, style: TextStyles.itemName),
                                Text(
                                  months.$1 == months.$2
                                      ? _range(months)
                                      : '${_range(months)}, I count '
                                            '${food.months}',
                                  style: TextStyles.note,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 16),
                Text(
                  'Bread, vegetables, fruit and anything I don’t know are not '
                  'in that chart. They get ${Food.other.months} months, which '
                  'is my own careful guess. You can change the date of any '
                  'food.',
                ),
                const SizedBox(height: 16),
                SelectableText(
                  'foodsafety.gov/food-safety-charts/cold-food-storage-charts',
                  style: TextStyles.note.copyWith(color: Palette.night),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
