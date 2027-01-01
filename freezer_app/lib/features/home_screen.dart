import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/wording.dart';
import 'package:freezer_app/features/add_sheet.dart';
import 'package:freezer_app/features/freezers_screen.dart';
import 'package:freezer_app/features/item_screen.dart';
import 'package:freezer_app/features/settings_screen.dart';
import 'package:freezer_app/ui/buttons.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// One freezer: the food to eat first in the penguin's hands, the rest below.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// The penguin ducks behind the list while a long list is scrolled.
  bool _ducked = false;

  bool _onScroll(ScrollNotification scroll) {
    final offset = scroll.metrics.pixels;
    if (!_ducked && offset > 24) setState(() => _ducked = true);
    if (_ducked && offset <= 0) setState(() => _ducked = false);
    return false;
  }

  Future<void> _add(Freezer freezer) async {
    ref.read(undoProvider.notifier).dismiss();
    setState(() => _ducked = false);
    await showAddSheet(context, freezer);
    if (mounted) ref.read(penguinProvider.notifier).settle();
  }

  @override
  Widget build(BuildContext context) {
    final freezer = ref.watch(currentFreezerProvider);
    final items = ref.watch(itemsProvider);
    if (items.hasError || ref.watch(freezersProvider).hasError) {
      return const _LoadError();
    }
    final all = items.value;
    if (freezer == null || all == null) {
      return const Scaffold(backgroundColor: Palette.sun);
    }
    final inside = all.where((i) => i.freezerId == freezer.id).toList();
    final first = inside.firstOrNull;
    final rest = inside.skip(1).toList();

    return Scaffold(
      backgroundColor: Palette.sun,
      // The sheet rises above the keyboard by itself.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, screen) => Stack(
            children: [
              Column(
                children: [
                  _Header(freezer: freezer, first: first),
                  _Stage(height: _stageHeight(screen.maxHeight), first: first),
                  Expanded(
                    child: Material(
                      color: Palette.white,
                      shape: panelShape,
                      clipBehavior: Clip.antiAlias,
                      child: Container(
                        constraints: const BoxConstraints.expand(),
                        // Rows end above the button, never half behind it.
                        padding: EdgeInsets.only(
                          bottom: _BottomBar.heightOf(context),
                        ),
                        child: first == null
                            ? const _EmptyNote()
                            : NotificationListener(
                                onNotification: _onScroll,
                                child: _Rest(rest),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _BottomBar(onAdd: () => _add(freezer)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Room for the penguin: all of it on a tall screen, at least its whole
  /// head on a short one, none when even that does not fit.
  double _stageHeight(double screen) {
    final header = MediaQuery.textScalerOf(context).scale(168);
    final head = Penguin.headHeight(214) + 24;
    final full = min(screen - header - 332, 256.0);
    if (full < head) return screen - header - head < 240 ? 0 : head;
    return _ducked ? head : full;
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.freezer, required this.first});

  final Freezer freezer;
  final FrozenItem? first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = this.first;
    final title = first == null
        ? 'I’m hungry'
        : 'Eat the ${inSentence(first.name)} first';
    final subtitle = first == null
        ? 'Feed me the first thing you froze.'
        : '${packs(first.packs)}, '
              '${inSentence(bestFor(first.daysLeft(ref.watch(todayProvider))))}';
    return Padding(
      // The settings icon, not its touch area, lines up with the edge.
      padding: const EdgeInsets.only(left: 20, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Pressable(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FreezersScreen(),
                      ),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          Flexible(
                            child: Text(
                              freezer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.button,
                            ),
                          ),
                          const LineIcon(Glyph.down, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              RoundButton(
                Glyph.settings,
                label: 'Settings',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.title.copyWith(
                            fontSize: title.length > 25 ? 27 : 34,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(subtitle),
                    ],
                  ),
                ),
                if (first != null)
                  PillButton(
                    'Ate one',
                    onPressed: () =>
                        ref.read(undoProvider.notifier).eatOne(first),
                    color: Palette.night,
                    textColor: Palette.white,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the penguin stands. Only its feet go out of sight when it is short.
class _Stage extends ConsumerStatefulWidget {
  const _Stage({required this.height, required this.first});

  final double height;
  final FrozenItem? first;

  @override
  ConsumerState<_Stage> createState() => _StageState();
}

class _StageState extends ConsumerState<_Stage>
    with SingleTickerProviderStateMixin {
  late final _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  static TweenSequence<double> _curve(double rest, double up, double down) =>
      TweenSequence([
        TweenSequenceItem(
          tween: Tween(begin: rest, end: up).chain(CurveTween(curve: easeOut)),
          weight: 35,
        ),
        TweenSequenceItem(
          tween: Tween(begin: up, end: down).chain(CurveTween(curve: easeOut)),
          weight: 40,
        ),
        TweenSequenceItem(
          tween: Tween(
            begin: down,
            end: rest,
          ).chain(CurveTween(curve: easeOut)),
          weight: 25,
        ),
      ]);

  static final _lift = _curve(0, -14, 0);
  static final _width = _curve(1, .97, 1.05);
  static final _height = _curve(1, 1.05, .95);

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(penguinProvider.select((penguin) => penguin.hops), (_, _) {
      if (!MediaQuery.disableAnimationsOf(context)) _hop.forward(from: 0);
    });
    final gift = ref.watch(penguinProvider.select((penguin) => penguin.gift));
    final first = widget.first;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : quick,
      curve: easeOut,
      height: widget.height,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(),
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: AnimatedBuilder(
            animation: _hop,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _lift.evaluate(_hop)),
              child: Transform.scale(
                alignment: Alignment.bottomCenter,
                scaleX: _width.evaluate(_hop),
                scaleY: _height.evaluate(_hop),
                child: child,
              ),
            ),
            child: Penguin(
              food: gift ?? first?.food.art,
              mood: switch (gift) {
                _? => PenguinMood.happy,
                null when first == null => PenguinMood.hungry,
                null => PenguinMood.calm,
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(32, 32, 32, 12),
    child: Column(
      spacing: 8,
      children: [
        Text('Nothing in here yet', style: TextStyles.listTitle),
        const Text(
          'Tap Feed me when something goes in the freezer. I’ll work out the '
          'date and tell you what to eat first.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _Rest extends StatelessWidget {
  const _Rest(this.items);

  final List<FrozenItem> items;

  @override
  Widget build(BuildContext context) => ListView.builder(
    // Lets the last row rise above the undo offer.
    padding: const EdgeInsets.only(bottom: 64),
    itemCount: items.isEmpty ? 0 : items.length + 1,
    itemBuilder: (context, index) => index == 0
        ? Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Semantics(
              header: true,
              child: Text('Then these', style: TextStyles.listTitle),
            ),
          )
        : _ItemRow(items[index - 1], key: ValueKey(items[index - 1].id)),
  );
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow(this.item, {super.key});

  final FrozenItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = item.daysLeft(ref.watch(todayProvider));
    final left = days > 0 ? '${timeLeft(days)} left' : 'best used now';
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 20),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Pressable(
              onPressed: () => openItem(context, item),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  spacing: 12,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Palette.urgency(days),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: SizedBox.square(
                        dimension: 52,
                        child: Center(child: FoodIcon(item.food.art, size: 38)),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.itemName,
                          ),
                          Text(
                            '${packs(item.packs)}, $left',
                            style: TextStyles.note,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          RoundButton(
            Glyph.fork,
            label: 'Ate one ${inSentence(item.name)}',
            onPressed: () => ref.read(undoProvider.notifier).eatOne(item),
            color: Palette.lilac,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.onAdd});

  /// Height of the button and the space around it.
  static double heightOf(BuildContext context) =>
      60 + 12 + max(MediaQuery.viewPaddingOf(context).bottom, 20);

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offer = ref.watch(undoProvider);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          if (offer != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Material(
                color: Palette.night,
                shape: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.only(left: 20, right: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            offer.message,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.note.copyWith(
                              color: Palette.white,
                            ),
                          ),
                        ),
                      ),
                      PillButton(
                        'Undo',
                        onPressed: ref.read(undoProvider.notifier).undo,
                        color: Palette.night,
                        textColor: Palette.sun,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          PillButton(
            'Feed me',
            glyph: Glyph.plus,
            height: 60,
            color: Palette.coral,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Palette.sun,
    body: Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Your list could not be opened. Nothing was deleted. Close the app '
          'and open it again.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
