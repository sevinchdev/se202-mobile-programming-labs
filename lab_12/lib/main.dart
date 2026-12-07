import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await FavouritesDb.open();
  runApp(PeopleBookApp(settings: SettingsStore(prefs), favouritesDb: db));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settings,
    required this.favouritesDb,
  });

  final SettingsStore settings;
  final FavouritesDb favouritesDb;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PeopleApi>(create: (_) => PeopleApi()),
        RepositoryProvider<SettingsStore>.value(value: settings),
        RepositoryProvider<FavouritesDb>.value(value: favouritesDb),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>(
            create: (_) => SettingsCubit(settings),
          ),
          BlocProvider<PeopleCubit>(
            create: (context) => PeopleCubit(
              context.read<PeopleApi>(),
              context.read<SettingsStore>(),
            )..load(),
          ),
          BlocProvider<FavouritesCubit>(
            create: (context) =>
                FavouritesCubit(context.read<FavouritesDb>())..load(),
          ),
        ],
        child: BlocListener<SettingsCubit, Settings>(
          listenWhen: (a, b) =>
              a.pageSize != b.pageSize ||
              !listEquals(a.nationalities, b.nationalities),
          listener: (context, _) => context.read<PeopleCubit>().load(),
          child: BlocBuilder<SettingsCubit, Settings>(
            buildWhen: (a, b) => a.darkMode != b.darkMode,
            builder: (context, s) => MaterialApp(
              title: 'People Book',
              theme: ThemeData(colorSchemeSeed: Colors.indigo),
              darkTheme: ThemeData(
                colorSchemeSeed: Colors.indigo,
                brightness: Brightness.dark,
              ),
              themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
              home: const PeopleScreen(),
            ),
          ),
        ),
      ),
    );
  }
}