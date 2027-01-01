import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/ui/buttons.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Quick add: one tap is one pack. The penguin stays in sight above it.
Future<void> showAddSheet(BuildContext context, Freezer freezer) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      barrierColor: Colors.transparent,
      backgroundColor: Palette.white,
      shape: panelShape,
      builder: (_) => _AddSheet(freezer),
    );

class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet(this.freezer);

  final Freezer freezer;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  final _typed = TextEditingController();
  final _added = <Food, int>{};
  String _message = 'Tap what you froze. The date sets itself.';

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _add(String name, [Food? food]) async {
    final item = await ref
        .read(freezerRepositoryProvider)
        .addItem(freezerId: widget.freezer.id, name: name, food: food);
    if (!mounted) return;
    ref.read(penguinProvider.notifier).receive(item.food.art);
    final bestBy = MaterialLocalizations.of(context)
        .formatShortDate(item.bestBy);
    setState(() {
      _message = '${item.name} is in. Best by $bestBy.';
      if (food != null) _added.update(food, (n) => n + 1, ifAbsent: () => 1);
    });
  }

  Future<void> _addTyped() async {
    final name = _typed.text.trim();
    if (name.isEmpty) return;
    _typed.clear();
    await _add(name);
  }

  Future<void> _done() async {
    await _addTyped();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('What went in?', style: TextStyles.sheetTitle),
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(_message, style: TextStyles.note),
          ),
          const SizedBox(height: 16),
          _tiles(Food.quickAdd.take(3)),
          const SizedBox(height: 8),
          _tiles(Food.quickAdd.skip(3)),
          const SizedBox(height: 16),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: TextField(
                  controller: _typed,
                  style: TextStyles.body.copyWith(color: Palette.night),
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 60,
                  // The keyboard stays open for the next food.
                  onEditingComplete: _addTyped,
                  decoration: const InputDecoration(
                    hintText: 'Something else',
                    counterText: '',
                  ),
                ),
              ),
              PillButton('Done', onPressed: _done, color: Palette.coral),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _tiles(Iterable<Food> foods) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [for (final food in foods) Expanded(child: _tile(food))],
    ),
  );

  Widget _tile(Food food) {
    final added = _added[food];
    return Pressable(
      onPressed: () => _add(food.label, food),
      color: added == null ? Palette.lemon : Palette.sun,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FoodIcon(food.art, size: 46, details: Palette.coral),
            const SizedBox(height: 4),
            Text(
              food.label,
              textAlign: TextAlign.center,
              style: TextStyles.bold(TextStyles.note),
            ),
            Text(
              added == null ? '${food.months} months' : '$added added',
              style: TextStyles.small,
            ),
          ],
        ),
      ),
    );
  }
}
