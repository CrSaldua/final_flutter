import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://walijxxyrablejmhlyqz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndhbGlqeHh5cmFibGVqbWhseXF6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA4OTAwODYsImV4cCI6MjA4NjQ2NjA4Nn0.V6Pl2OOm7plRMEzwO-vKeZlIECkej2tTxPprWizXtFg',
  );
  runApp(const CristianPortfolioApp());
}

final supabase = Supabase.instance.client;

class UserProfile {
  String name, bio, email, phone, location;
  UserProfile({required this.name, required this.bio, required this.email, required this.phone, required this.location});
}

UserProfile myProfile = UserProfile(
  name: "Cristian Saldua",
  bio: "I am a passionate student developer currently exploring the world of mobile and web applications...",
  email: "cristian.saldua@example.com",
  phone: "+63 912 345 6789",
  location: "Manila, Philippines",
);

class CristianPortfolioApp extends StatefulWidget {
  const CristianPortfolioApp({super.key});

  @override
  State<CristianPortfolioApp> createState() => _CristianPortfolioAppState();
}

class _CristianPortfolioAppState extends State<CristianPortfolioApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        primaryColor: const Color(0xFF0D6EFD),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        useMaterial3: true,
        primaryColor: const Color(0xFF0D6EFD),
      ),
      themeMode: _themeMode,
      home: MainNavigationScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onThemeChanged: _toggleTheme,
      ),
    );
  }
}