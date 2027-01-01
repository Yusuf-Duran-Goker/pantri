import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/domain/day.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/wording.dart';
import 'package:freezer_app/ui/buttons.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> openItem(BuildContext context, FrozenItem item) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => ItemScreen(item)));

/// One food, held by the penguin: how many packs, until when, and where.
class ItemScreen extends ConsumerStatefulWidget {
  const ItemScreen(this.item, {super.key});

  final FrozenItem item;

  @override
  ConsumerState<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends ConsumerState<ItemScreen> {
  /// The last version seen. It stays on screen while the page closes after
  /// the last pack is gone.
  late FrozenItem _item = widget.item;

  Future<void> _eatOne() async {
    final wasLast = _item.packs == 1;
    await ref.read(undoProvider.notifier).eatOne(_item);
    if (wasLast && mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    await ref.read(undoProvider.notifier).remove(_item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(itemsProvider).value ?? const [];
    _item = items.where((i) => i.id == _item.id).firstOrNull ?? _item;
    final item = _item;
    final today = ref.watch(todayProvider);
    final days = item.daysLeft(today);
    final repository = ref.read(freezerRepositoryProvider);
    final date = MaterialLocalizations.of(context).formatShortDate;
    final freezer = (ref.watch(freezersProvider).value ?? const [])
        .where((f) => f.id == item.freezerId)
        .firstOrNull;

    return Scaffold(
      backgroundColor: Palette.urgency(days),
      body: LayoutBuilder(
        builder: (context, screen) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                // Shows at least the penguin's whole head.
                height: (screen.maxHeight * .384).clamp(200, 324),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topCenter,
                        minWidth: 0,
                        maxHeight: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: Penguin(food: item.food.art, width: 250),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: RoundButton(
                            Glyph.back,
                            label: 'Back',
                            onPressed: () => Navigator.of(context).pop(),
                            color: Palette.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Material(
                color: Palette.white,
                shape: panelShape,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(item.name, style: TextStyles.title),
                        ),
                        const SizedBox(height: 8),
                        Text(bestFor(days)),
                        const SizedBox(height: 12),
                        _Stepper(
                          label: 'Packs',
                          value: '${item.packs}',
                          lessLabel: 'One pack fewer',
                          onLess: item.packs == 1
                              ? null
                              : () => repository.editItem(
                                  item.id,
                                  packs: item.packs - 1,
                                ),
                          moreLabel: 'One pack more',
                          onMore: () => repository.editItem(
                            item.id,
                            packs: item.packs + 1,
                          ),
                        ),
                        _Stepper(
                          label: 'Best by',
                          value: date(item.bestBy),
                          lessLabel: 'One month sooner',
                          onLess: days <= 0
                              ? null
                              : () {
                                  final sooner = addMonths(item.bestBy, -1);
                                  repository.editItem(
                                    item.id,
                                    bestBy: sooner.isBefore(today)
                                        ? today
                                        : sooner,
                                  );
                                },
                          moreLabel: 'One month later',
                          onMore: () => repository.editItem(
                            item.id,
                            bestBy: addMonths(item.bestBy, 1),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16,
                          children: [
                            Expanded(
                              child: _Fact(
                                'Frozen',
                                item.frozenOn == today
                                    ? 'Today'
                                    : date(item.frozenOn),
                              ),
                            ),
                            Expanded(
                              child: _Fact('Where', freezer?.name ?? ''),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Kept frozen, it stays safe after this date. The '
                          'taste is what fades.',
                          style: TextStyles.note,
                        ),
                        const SizedBox(height: 20),
                        const Spacer(),
                        Row(
                          spacing: 8,
                          children: [
                            PillButton(
                              'Remove',
                              height: 60,
                              onPressed: _remove,
                              color: Palette.lilac,
                            ),
                            Expanded(
                              child: PillButton(
                                'Ate one',
                                height: 60,
                                onPressed: _eatOne,
                                color: Palette.coral,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(label, style: TextStyles.note),
        Text(value, style: TextStyles.itemName),
      ],
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.lessLabel,
    required this.onLess,
    required this.moreLabel,
    required this.onMore,
  });

  final String label;
  final String value;
  final String lessLabel;

  /// Null when it cannot go lower.
  final VoidCallback? onLess;
  final String moreLabel;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      spacing: 8,
      children: [
        Expanded(child: _Fact(label, value)),
        Opacity(
          opacity: onLess == null ? .4 : 1,
          child: RoundButton(
            Glyph.minus,
            label: lessLabel,
            onPressed: onLess,
            color: Palette.lilac,
          ),
        ),
        RoundButton(
          Glyph.plus,
          label: moreLabel,
          onPressed: onMore,
          color: Palette.lilac,
        ),
      ],
    ),
  );
}
