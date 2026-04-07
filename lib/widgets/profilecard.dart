import 'package:flutter/material.dart';

class ProfileCard extends StatelessWidget {
  final Map<String, dynamic> user;

  const ProfileCard({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    final name =
        "${user['first_name'] ?? ''} ${user['last_name'] ?? ''}".trim();
    final email = user['email'] ?? '';
    final avatar = user['avatar_url'];

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 28,
          backgroundImage:
              avatar != null ? NetworkImage(avatar) : null,
          child: avatar == null ? const Icon(Icons.person) : null,
        ),
        title: Text(
          name.isEmpty ? "No Name" : name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(email),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () {},
        ),
      ),
    );
  }
}