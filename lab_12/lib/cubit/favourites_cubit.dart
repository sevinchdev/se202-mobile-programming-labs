import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    this.people = const [],
    this.uuids = const {},
    this.notes = const {},
    this.count = 0,
    this.query = '',
  });

  final List<Person> people; // what the screen shows (filtered by query)
  final Set<String> uuids; // ALL favourites, so stars are always correct
  final Map<String, String> notes; // uuid -> note, for all favourites
  final int count;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesState());

  final FavouritesDb _db;

  Future<void> load({String? query}) async {
    final q = query ?? state.query;
    final all = await _db.all();
    final shown = q.isEmpty ? all : await _db.search(q);
    final count = await _db.count();
    if (isClosed) return;
    emit(FavouritesState(
      people: shown,
      uuids: {for (final p in all) p.uuid},
      notes: {
        for (final p in all)
          if (p.note != null) p.uuid: p.note!,
      },
      count: count,
      query: q,
    ));
  }

  Future<void> search(String text) => load(query: text);

  Future<void> toggle(Person person) async {
    if (state.uuids.contains(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String text) async {
    final trimmed = text.trim();
    await _db.updateNote(uuid, trimmed.isEmpty ? null : trimmed);
    await load();
  }
}