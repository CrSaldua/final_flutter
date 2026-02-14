import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'skills_screen.dart';
import 'projects_screen.dart'; // Ensure you have this file created!
import 'friends_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const MainNavigationScreen({
    super.key, 
    required this.isDarkMode, 
    required this.onThemeChanged
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    // UPDATED: Added ProjectsScreen to the list
    final List<Widget> screens = [
      CombinedHomePage(onUpdate: _refresh),
      const SkillsScreen(),
      const ProjectsScreen(),
      const FriendsScreen(),
      SettingsScreen(
        isDarkMode: widget.isDarkMode, 
        onThemeChanged: widget.onThemeChanged
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFF0D6EFD),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed, // Fixed is required for 4+ items
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.bolt), label: "Skills"),
          BottomNavigationBarItem(icon: Icon(Icons.folder_special_rounded), label: "Projects"),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Friends"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}