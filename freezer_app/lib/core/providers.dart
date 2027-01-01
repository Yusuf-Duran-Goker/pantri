import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';
import 'package:freezer_app/domain/day.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/reminder.dart';
import 'package:freezer_app/domain/wording.dart';
import 'package:freezer_app/services/backup_files.dart';
import 'package:freezer_app/services/reminders.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final freezerRepositoryProvider = Provider<FreezerRepository>(
  (ref) => FreezerRepository(ref.watch(appDatabaseProvider)),
);

final freezersProvider = StreamProvider<List<Freezer>>(
  (ref) => ref.watch(freezerRepositoryProvider).watchFreezers(),
);

/// Everything in every freezer, the food to eat first on top.
final itemsProvider = StreamProvider<List<FrozenItem>>(
  (ref) => ref.watch(freezerRepositoryProvider).watchItems(),
);

/// Today's date. It moves on when the app comes back to the front, so a phone
/// left overnight does not show yesterday's count.
final todayProvider = NotifierProvider<Today, DateTime>(Today.new);

class Today extends Notifier<DateTime> {
  @override
  DateTime build() {
    final listener = AppLifecycleListener(
      onResume: () => state = dayOf(DateTime.now()),
    );
    ref.onDispose(listener.dispose);
    return dayOf(DateTime.now());
  }
}

/// The freezer on the home screen. Null, or one deleted since, means the
/// first: read [currentFreezerProvider] instead.
final chosenFreezerProvider = NotifierProvider<ChosenFreezer, String?>(
  ChosenFreezer.new,
);

class ChosenFreezer extends Notifier<String?> {
  @override
  String? build() => null;

  void choose(String id) => state = id;
}

final currentFreezerProvider = Provider<Freezer?>((ref) {
  final freezers = ref.watch(freezersProvider).value ?? const [];
  final chosen = ref.watch(chosenFreezerProvider);
  return freezers.where((f) => f.id == chosen).firstOrNull ??
      freezers.firstOrNull;
});

/// Read from the phone before the first screen, see `main.dart`.
final preferencesProvider = Provider<SharedPreferencesWithCache>(
  (ref) => throw UnimplementedError('main() provides it'),
);

typedef Settings = ({bool reminder, bool reactions});

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<Settings> {
  static const _reminder = 'weeklyReminder';
  static const _reactions = 'penguinReactions';
  static const keys = {_reminder, _reactions};

  @override
  Settings build() {
    final saved = ref.watch(preferencesProvider);
    return (
      reminder: saved.getBool(_reminder) ?? false,
      reactions: saved.getBool(_reactions) ?? true,
    );
  }

  Future<void> setReminder(bool on) {
    state = (reminder: on, reactions: state.reactions);
    return ref.read(preferencesProvider).setBool(_reminder, on);
  }

  Future<void> setReactions(bool on) {
    state = (reminder: state.reminder, reactions: on);
    return ref.read(preferencesProvider).setBool(_reactions, on);
  }
}

final backupFilesProvider = Provider<BackupFiles>((ref) => PhoneBackupFiles());

final remindersProvider = Provider<Reminders>((ref) => PhoneReminders());

/// What the next weekly reminder will say. Null when no food is listed.
final reminderTextProvider = Provider<ReminderText?>(
  (ref) => reminderText(ref.watch(itemsProvider).value ?? const []),
);

/// Keeps the phone's reminder in step with the switch and the list, for as
/// long as the app watches it.
final reminderSyncProvider = Provider<void>((ref) {
  if (!ref.watch(itemsProvider.select((items) => items.hasValue))) return;
  // A new day is also when a traveler's time zone is noticed.
  ref.watch(todayProvider);
  final on = ref.watch(settingsProvider.select((s) => s.reminder));
  final text = on ? ref.watch(reminderTextProvider) : null;
  final reminders = ref.watch(remindersProvider);
  unawaited(text == null ? reminders.cancel() : reminders.schedule(text));
});

/// What the penguin is doing.
typedef PenguinState = ({FoodArt? gift, int hops});

final penguinProvider = NotifierProvider<PenguinReactions, PenguinState>(
  PenguinReactions.new,
);

class PenguinReactions extends Notifier<PenguinState> {
  @override
  PenguinState build() => (gift: null, hops: 0);

  /// Food went in: the penguin takes it, hops and smiles.
  void receive(FoodArt art) {
    if (_on) state = (gift: art, hops: state.hops + 1);
  }

  /// Food was eaten: one hop.
  void hop() {
    if (_on) state = (gift: null, hops: state.hops + 1);
  }

  /// Back to holding the food to eat first.
  void settle() => state = (gift: null, hops: state.hops);

  bool get _on => ref.read(settingsProvider).reactions;
}

/// The last change that can still be undone, for a few seconds.
typedef UndoOffer = ({Removal removal, String message});

final undoProvider = NotifierProvider<Undo, UndoOffer?>(Undo.new);

class Undo extends Notifier<UndoOffer?> {
  static const shownFor = Duration(seconds: 6);

  Timer? _timer;

  @override
  UndoOffer? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  Future<void> eatOne(FrozenItem item) async => _offer(
    await ref.read(freezerRepositoryProvider).eatOne(item.id),
    'Ate one',
  );

  Future<void> remove(FrozenItem item) async => _offer(
    await ref.read(freezerRepositoryProvider).removeItem(item.id),
    'Removed',
  );

  Future<void> undo() async {
    final offer = state;
    dismiss();
    if (offer == null) return;
    await ref.read(freezerRepositoryProvider).undo(offer.removal);
  }

  void dismiss() {
    _timer?.cancel();
    state = null;
  }

  void _offer(Removal? removal, String verb) {
    if (removal == null) return;
    _timer?.cancel();
    _timer = Timer(shownFor, dismiss);
    state = (
      removal: removal,
      message: '$verb ${inSentence(removal.item.name)}',
    );
    ref.read(penguinProvider.notifier).hop();
  }
}
