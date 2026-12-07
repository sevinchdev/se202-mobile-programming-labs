import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  String get _birthdayText =>
      '${person.birthday.toIso8601String().substring(0, 10)} (age ${person.age})';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocSelector<FavouritesCubit, FavouritesState, bool>(
            selector: (s) => s.uuids.contains(person.uuid),
            builder: (context, isFavourite) => IconButton(
              icon: Icon(isFavourite ? Icons.star : Icons.star_border),
              color: isFavourite ? Colors.amber : null,
              tooltip:
                  isFavourite ? 'Remove from favourites' : 'Add to favourites',
              onPressed: () =>
                  context.read<FavouritesCubit>().toggle(person),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 160,
                  height: 160,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.person, size: 80),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.email, label: 'Email', value: person.email),
          _InfoRow(icon: Icons.phone, label: 'Phone', value: person.phone),
          _InfoRow(
            icon: Icons.location_on,
            label: 'Address',
            value: '${person.city}, ${person.postcode}, ${person.country}',
          ),
          _InfoRow(
            icon: Icons.cake,
            label: 'Birthday',
            value: _birthdayText,
          ),
          _InfoRow(
            icon: Icons.map,
            label: 'Coordinates',
            value: '${person.latitude}, ${person.longitude}',
          ),
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, s) {
              if (!s.uuids.contains(person.uuid)) {
                return const SizedBox.shrink();
              }
              final note = s.notes[person.uuid];
              return ListTile(
                leading: const Icon(Icons.edit_note),
                title: const Text('Note'),
                subtitle: Text(note ?? 'Tap to add a note'),
                onTap: () => _editNote(context, note ?? ''),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(BuildContext context, String current) async {
    final cubit = context.read<FavouritesCubit>();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(initial: current),
    );
    if (text != null) await cubit.updateNote(person.uuid, text);
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Note'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'Write a short note'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}