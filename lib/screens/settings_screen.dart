import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("settings")),

      body: ListView(
        children: [

          ListTile(
            leading: const Icon(Icons.dark_mode),
            title: const Text("theme"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.language),
            title: const Text("language"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("privacy"),
            onTap: () {},
          ),

        ],
      ),
    );
  }
}