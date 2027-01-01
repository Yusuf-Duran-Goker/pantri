import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/data/backup.dart';
import 'package:freezer_app/domain/wording.dart';
import 'package:freezer_app/features/dates_screen.dart';
import 'package:freezer_app/ui/buttons.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// The phone does not let this app show notifications.
  bool _blocked = false;

  /// A file screen is open, or the list is being replaced.
  bool _busy = false;

  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    // The user may come back from the phone's settings.
    _listener = AppLifecycleListener(onResume: _checkPermission);
    _checkPermission();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    // Before the switch is used, "not allowed" only means "not asked yet".
    if (!_blocked && !ref.read(settingsProvider).reminder) return;
    final allowed = await ref.read(remindersProvider).allowed();
    if (mounted) setState(() => _blocked = !allowed);
  }

  Future<void> _setReminder(bool on) async {
    final allowed = !on || await ref.read(remindersProvider).allow();
    if (!mounted) return;
    setState(() => _blocked = !allowed);
    if (allowed) await ref.read(settingsProvider.notifier).setReminder(on);
  }

  Future<void> _save() => _run(() async {
    final backup = await ref.read(freezerRepositoryProvider).makeBackup();
    final day = backup.savedAt.toIso8601String().substring(0, 10);
    final saved = await ref
        .read(backupFilesProvider)
        .save('freezer-backup-$day.json', backup.encode());
    return saved ? 'Backup saved' : null;
  }, failed: 'The backup could not be saved. Try another folder.');

  Future<void> _bringBack() => _run(() async {
    final text = await ref.read(backupFilesProvider).open();
    if (text == null || !mounted) return null;
    final backup = Backup.parse(text);
    final repository = ref.read(freezerRepositoryProvider);
    final now = await repository.makeBackup();
    if (!mounted) return null;
    final day = MaterialLocalizations.of(context)
        .formatMediumDate(backup.savedAt);
    final sure = await confirm(
      context,
      title: 'Replace your list?',
      text:
          'You have ${packs(now.packs)} listed now. The backup from $day has '
          '${packs(backup.packs)} and takes their place. This cannot be '
          'undone.',
      no: 'Keep mine',
      yes: 'Replace',
    );
    if (!sure) return null;
    // An undo for the old list would have nowhere to go back to.
    ref.read(undoProvider.notifier).dismiss();
    await repository.restore(backup);
    return 'Your list is back';
  }, failed: 'The file could not be opened. Your list did not change.');

  /// Runs one backup action and says how it went. Null means the user
  /// changed their mind.
  Future<void> _run(
    Future<String?> Function() action, {
    required String failed,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } on NewerBackup {
      message = 'This backup needs a newer version of the app.';
    } on FormatException {
      message = 'That file is not a backup. Your list did not change.';
    } on Exception {
      message = failed;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: Palette.night,
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(28)),
          ),
          content: Text(
            message,
            style: TextStyles.note.copyWith(color: Palette.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final reminder = ref.watch(reminderTextProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenTitle('Settings'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  24 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Palette.sun,
                      borderRadius: BorderRadius.all(Radius.circular(28)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 4,
                        children: [
                          _SwitchRow(
                            'Weekly reminder',
                            note: 'Sundays at 5:00 PM',
                            value: settings.reminder,
                            onChanged: _setReminder,
                          ),
                          _Preview(
                            title: switch (reminder) {
                              _ when _blocked => 'Notifications are off',
                              final text? => text.title,
                              null => 'Nothing to eat yet',
                            },
                            body: switch (reminder) {
                              _ when _blocked =>
                                'Turn them on for this app in your phone’s '
                                    'settings, then come back.',
                              final text? => text.body,
                              null => 'Feed me first, then I can remind you.',
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SwitchRow(
                    'Penguin reactions',
                    note: 'Hops and smiles when you add food',
                    value: settings.reactions,
                    onChanged: ref.read(settingsProvider.notifier).setReactions,
                  ),
                  _LinkRow(
                    'Save a backup',
                    note: 'Keeps a copy of your list as a file',
                    glyph: Glyph.save,
                    onPressed: _save,
                  ),
                  _LinkRow(
                    'Bring back a backup',
                    note: 'Opens a file you saved before',
                    glyph: Glyph.open,
                    onPressed: _bringBack,
                  ),
                  _LinkRow(
                    'Where the dates come from',
                    note: 'FoodSafety.gov freezer times',
                    glyph: Glyph.next,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DatesScreen(),
                      ),
                    ),
                  ),
                  _LinkRow(
                    'Licenses',
                    note: 'The open source work in this app',
                    glyph: Glyph.next,
                    onPressed: () => showLicensePage(context: context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the reminder will look like, or why it cannot come.
class _Preview extends StatelessWidget {
  const _Preview({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Palette.white,
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(title, style: TextStyles.bold(TextStyles.note)),
          Text(
            body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyles.note,
          ),
        ],
      ),
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow(
    this.title, {
    required this.note,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: _RowText(
          title,
          note: note,
          trailing: _Switch(on: value),
        ),
      ),
    ),
  );
}

class _Switch extends StatelessWidget {
  const _Switch({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : quick,
    curve: easeOut,
    width: 52,
    height: 32,
    padding: const EdgeInsets.all(4),
    alignment: on ? Alignment.centerRight : Alignment.centerLeft,
    decoration: BoxDecoration(
      color: on ? Palette.night : Palette.white,
      border: Border.all(color: Palette.night, width: 2),
      borderRadius: BorderRadius.circular(16),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: on ? Palette.sun : Palette.night,
        shape: BoxShape.circle,
      ),
      child: const SizedBox.square(dimension: 20),
    ),
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow(
    this.title, {
    required this.note,
    required this.glyph,
    required this.onPressed,
  });

  final String title;
  final String note;
  final Glyph glyph;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    child: _RowText(title, note: note, trailing: LineIcon(glyph)),
  );
}

class _RowText extends StatelessWidget {
  const _RowText(this.title, {required this.note, required this.trailing});

  final String title;
  final String note;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 68),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyles.itemName),
                Text(note, style: TextStyles.note),
              ],
            ),
          ),
          trailing,
        ],
      ),
    ),
  );
}
