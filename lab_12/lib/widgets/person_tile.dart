import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, this.onTap});

  final Person person;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 48,
            height: 48,
            color: Colors.grey.shade300,
            child: const Icon(Icons.person),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: BlocSelector<FavouritesCubit, FavouritesState, bool>(
        selector: (s) => s.uuids.contains(person.uuid),
        builder: (context, isFavourite) => IconButton(
          icon: Icon(isFavourite ? Icons.star : Icons.star_border),
          color: isFavourite ? Colors.amber : null,
          tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
          onPressed: () => context.read<FavouritesCubit>().toggle(person),
        ),
      ),
    );
  }
}