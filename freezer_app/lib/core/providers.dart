import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';
import 'package:freezer_app/domain/day.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:freezer_app/domain/wording.dart';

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

/// What the penguin is doing.
typedef PenguinState = ({FoodArt? gift, int hops});

final penguinProvider = NotifierProvider<PenguinReactions, PenguinState>(
  PenguinReactions.new,
);

class PenguinReactions extends Notifier<PenguinState> {
  @override
  PenguinState build() => (gift: null, hops: 0);

  /// Food went in: the penguin takes it, hops and smiles.
  void receive(FoodArt art) => state = (gift: art, hops: state.hops + 1);

  /// Food was eaten: one hop.
  void hop() => state = (gift: null, hops: state.hops + 1);

  /// Back to holding the food to eat first.
  void settle() => state = (gift: null, hops: state.hops);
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
