import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavouritesCubit>();

    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FavouritesCubit, FavouritesState>(
          builder: (context, s) => Text('Favourites (${s.count})'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name',
                border: OutlineInputBorder(),
              ),
              onChanged: cubit.search,
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, s) {
                if (s.people.isEmpty) {
                  return Center(
                    child: Text(s.query.isEmpty
                        ? 'No favourites yet'
                        : 'No matches'),
                  );
                }
                return ListView.builder(
                  itemCount: s.people.length,
                  itemBuilder: (context, i) {
                    final person = s.people[i];
                    return Dismissible(
                      key: ValueKey(person.uuid),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => cubit.remove(person.uuid),
                      child: PersonTile(
                        person: person,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PersonDetailsScreen(person: person),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}