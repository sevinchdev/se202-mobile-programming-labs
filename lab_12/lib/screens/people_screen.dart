import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'favourites_screen.dart';
import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People Book'),
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            tooltip: 'Favourites',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FavouritesScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          return switch (state) {
            PeopleLoading() =>
              const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<PeopleCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            PeopleLoaded() => RefreshIndicator(
                onRefresh: () => context.read<PeopleCubit>().refresh(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.people.length + 1,
                  itemBuilder: (context, index) {
                    if (index < state.people.length) {
                      return PersonTile(
                        person: state.people[index],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PersonDetailsScreen(
                              person: state.people[index],
                            ),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: state.loadingMore
                          ? const Center(child: CircularProgressIndicator())
                          : TextButton(
                              onPressed: () =>
                                  context.read<PeopleCubit>().loadMore(),
                              child: Text(
                                'Load more (${state.people.length} shown)',
                              ),
                            ),
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}