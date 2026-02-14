import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const SettingsScreen({
    super.key, 
    required this.isDarkMode, 
    required this.onThemeChanged
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("App Settings")),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            title: const Text("Theme Mode"),
            subtitle: Text(isDarkMode ? "Dark Mode Active" : "Light Mode Active"),
            trailing: Switch(
              value: isDarkMode,
              onChanged: (value) => onThemeChanged(value),
              activeThumbColor: const Color(0xFF0D6EFD),
            ),
          ),
          const Divider(),
          const ListTile(leading: Icon(Icons.notifications_none), title: Text("Notifications")),
          const ListTile(leading: Icon(Icons.help_outline), title: Text("Help & Support")),
        ],
      ),
    );
  }
}