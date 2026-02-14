import 'package:flutter/material.dart';

class SkillsScreen extends StatelessWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // This detects if the app is currently in Dark or Light mode
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    // This picks the right color based on the mode
    final Color itemColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color borderColor = isDark ? Colors.white10 : Colors.black12;

    return Scaffold(
      appBar: AppBar(title: const Text("Discovery")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("TECHNICAL SKILLS"),
            _buildGrid([
              _item("Flutter", Icons.flutter_dash, Colors.blue, itemColor, borderColor),
              _item("Dart", Icons.terminal, Colors.cyan, itemColor, borderColor),
              _item("Firebase", Icons.storage, Colors.orange, itemColor, borderColor),
              _item("Git", Icons.history, Colors.redAccent, itemColor, borderColor),
            ]),
            const SizedBox(height: 25),
            _sectionTitle("HOBBIES"),
            _buildGrid([
              _item("Gaming", Icons.videogame_asset, Colors.purpleAccent, itemColor, borderColor),
              _item("Coding", Icons.code, Colors.greenAccent, itemColor, borderColor),
              _item("Music", Icons.music_note, Colors.pinkAccent, itemColor, borderColor),
              _item("Photography", Icons.camera_alt, Colors.amber, itemColor, borderColor),
            ]),
            const SizedBox(height: 25),
            _sectionTitle("INTERESTS"),
            _buildGrid([
              _item("AI", Icons.psychology, Colors.indigoAccent, itemColor, borderColor),
              _item("Cybersecurity", Icons.security, Colors.teal, itemColor, borderColor),
              _item("Cloud Computing", Icons.cloud, Colors.blueGrey, itemColor, borderColor),
              _item("UX Design", Icons.draw, Colors.deepOrange, itemColor, borderColor),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 15, left: 5),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF0D6EFD),
                letterSpacing: 1.2)),
      );

  Widget _buildGrid(List<Widget> children) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 2.2,
        children: children,
      );

  // Added bgColor and brdrColor parameters to make it adaptive
  Widget _item(String text, IconData icon, Color color, Color bgColor, Color brdrColor) => Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: brdrColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Text(text,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      );
}