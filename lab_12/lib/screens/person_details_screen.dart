import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  String get _birthdayText =>
      '${person.birthday.toIso8601String().substring(0, 10)} (age ${person.age})';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(person.fullName)),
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
        ],
      ),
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