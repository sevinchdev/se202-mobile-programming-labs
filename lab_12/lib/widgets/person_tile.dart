import 'package:flutter/material.dart';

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
    );
  }
}