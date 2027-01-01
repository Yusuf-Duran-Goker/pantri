import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/wording.dart';
import 'package:freezer_app/ui/buttons.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Every freezer as a door. The penguin sits on the one shown at home.
class FreezersScreen extends ConsumerWidget {
  const FreezersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final freezers = ref.watch(freezersProvider).value ?? const <Freezer>[];
    final items = ref.watch(itemsProvider).value ?? const <FrozenItem>[];
    final current = ref.watch(currentFreezerProvider);
    final today = ref.watch(todayProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  RoundButton(
                    Glyph.back,
                    label: 'Back',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Semantics(
                      header: true,
                      child: const Text(
                        'Your freezers',
                        style: TextStyles.title,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  for (final freezer in freezers)
                    _Door(
                      freezer,
                      items: [
                        for (final item in items)
                          if (item.freezerId == freezer.id) item,
                      ],
                      today: today,
                      selected: freezer.id == current?.id,
                      onPressed: () {
                        ref
                            .read(chosenFreezerProvider.notifier)
                            .choose(freezer.id);
                        ref.read(undoProvider.notifier).dismiss();
                        Navigator.of(context).pop();
                      },
                      onEdit: () => _showFreezerSheet(
                        context,
                        freezer: freezer,
                        canDelete: freezers.length > 1,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: PillButton(
                'Add a freezer',
                glyph: Glyph.plus,
                height: 60,
                color: Palette.coral,
                onPressed: () => _showFreezerSheet(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Door extends StatelessWidget {
  const _Door(
    this.freezer, {
    required this.items,
    required this.today,
    required this.selected,
    required this.onPressed,
    required this.onEdit,
  });

  final Freezer freezer;
  final List<FrozenItem> items;
  final DateTime today;
  final bool selected;
  final VoidCallback onPressed;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final count = items.fold(0, (sum, item) => sum + item.packs);
    final next = items.firstOrNull;
    final days = next?.daysLeft(today) ?? 0;
    return Padding(
      padding: EdgeInsets.only(top: selected ? 72 : 16),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (selected)
            const Positioned(
              right: 28,
              top: -64,
              height: 66,
              width: 142,
              child: ExcludeSemantics(
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    maxHeight: double.infinity,
                    child: Penguin(width: 142),
                  ),
                ),
              ),
            ),
          Semantics(
            selected: selected,
            child: Pressable(
              onPressed: onPressed,
              color: selected ? Palette.sun : Palette.lilac,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(28)),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: 152,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 68, 24),
                  child: Row(
                    spacing: 18,
                    children: [
                      // The door's handle.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Palette.night,
                          borderRadius: BorderRadius.all(Radius.circular(5)),
                        ),
                        child: SizedBox(width: 10, height: 80),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              freezer.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.sheetTitle,
                            ),
                            const SizedBox(height: 8),
                            Text(packs(count), style: TextStyles.button),
                            const SizedBox(height: 2),
                            Text(
                              switch (next) {
                                null => 'Nothing inside yet',
                                _ when days > 0 =>
                                  'Next: ${next.name}, ${timeLeft(days)}',
                                _ => 'Next: ${next.name}, now',
                              },
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: RoundButton(
              Glyph.pencil,
              label: 'Edit ${freezer.name}',
              onPressed: onEdit,
            ),
          ),
        ],
      ),
    );
  }
}

/// Names a new freezer, or renames and deletes [freezer].
Future<void> _showFreezerSheet(
  BuildContext context, {
  Freezer? freezer,
  bool canDelete = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Palette.white,
  shape: panelShape,
  builder: (_) => _FreezerSheet(freezer, canDelete: canDelete),
);

class _FreezerSheet extends ConsumerStatefulWidget {
  const _FreezerSheet(this.freezer, {required this.canDelete});

  final Freezer? freezer;
  final bool canDelete;

  @override
  ConsumerState<_FreezerSheet> createState() => _FreezerSheetState();
}

class _FreezerSheetState extends ConsumerState<_FreezerSheet> {
  late final _name = TextEditingController(text: widget.freezer?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final repository = ref.read(freezerRepositoryProvider);
    if (widget.freezer case final freezer?) {
      await repository.renameFreezer(freezer.id, name);
    } else {
      await repository.addFreezer(name);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(Freezer freezer) async {
    final count = (ref.read(itemsProvider).value ?? const [])
        .where((item) => item.freezerId == freezer.id)
        .fold(0, (sum, item) => sum + item.packs);
    final sure =
        count == 0 ||
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: Palette.white,
                title: Text(
                  'Delete ${freezer.name}?',
                  style: TextStyles.listTitle.copyWith(color: Palette.night),
                ),
                content: Text(
                  'The ${packs(count)} listed in it will be deleted too. This '
                  'cannot be undone.',
                  style: TextStyles.body.copyWith(color: Palette.night),
                ),
                actions: [
                  PillButton(
                    'Keep it',
                    color: Palette.lilac,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  PillButton(
                    'Delete',
                    color: Palette.coral,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ) ==
            true;
    if (!sure || !mounted) return;
    // An undo for food of this freezer would have nowhere to go back to.
    ref.read(undoProvider.notifier).dismiss();
    await ref.read(freezerRepositoryProvider).deleteFreezer(freezer.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final freezer = widget.freezer;
    return SafeArea(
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
          spacing: 16,
          children: [
            Semantics(
              header: true,
              child: Text(
                freezer == null ? 'Name your freezer' : 'Edit freezer',
                style: TextStyles.sheetTitle,
              ),
            ),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              style: TextStyles.body.copyWith(color: Palette.night),
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                hintText: 'Garage chest',
                counterText: '',
              ),
            ),
            PillButton(
              freezer == null ? 'Add' : 'Save',
              height: 60,
              onPressed: _save,
              color: Palette.coral,
            ),
            if (freezer != null && widget.canDelete)
              PillButton(
                'Delete freezer',
                onPressed: () => _delete(freezer),
                color: Palette.lilac,
              ),
          ],
        ),
      ),
    );
  }
}
