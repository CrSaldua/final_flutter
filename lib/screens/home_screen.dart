  import 'package:flutter/material.dart';
  import 'package:flutter/services.dart'; // Required for Clipboard
  import 'package:url_launcher/url_launcher.dart';
  import '../main.dart';
  import 'edit_profile_screen.dart';

  class CombinedHomePage extends StatelessWidget {
    final VoidCallback onUpdate;
    const CombinedHomePage({super.key, required this.onUpdate});

    // --- HELPER: Launch URLs (Social Media) ---
    Future<void> _launchURL(String urlString) async {
      final Uri url = Uri.parse(urlString);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    }

    // --- HELPER: Custom Share Menu ---
    void _shareProfile(BuildContext context) {
      showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFF1E1E1E), 
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Visual "handle" at the top
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const Text(
                  "Share Portfolio",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 15),
                
                ListTile(
                  leading: const Icon(Icons.copy_all_rounded, color: Colors.white),
                  title: const Text("Copy clean link", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: "https://github.com/CrSaldua"));
                    Navigator.pop(context);
                    _showToast(context, "Clean link copied!");
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.link, color: Colors.white),
                  title: const Text("Copy link", style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: "https://github.com/CrSaldua"));
                    Navigator.pop(context);
                    _showToast(context, "Link copied to clipboard!");
                  },
                ),
                
                ListTile(
                  leading: const Icon(Icons.qr_code_2, color: Colors.white),
                  title: const Text("Create QR Code", style: TextStyle(color: Colors.white)),
                  onTap: () => Navigator.pop(context),
                ),
                
                ListTile(
                  leading: const Icon(Icons.download_rounded, color: Colors.white),
                  title: const Text("Save page as...", style: TextStyle(color: Colors.white)),
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    }

    // Helper for showing feedback (Toast)
    void _showToast(BuildContext context, String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF0D6EFD),
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      final bool isDark = Theme.of(context).brightness == Brightness.dark;
      final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
      final Color borderColor = isDark ? Colors.white10 : Colors.black12;

      return Scaffold(
        appBar: AppBar(
          title: const Text("My Personal Profile"),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () => _shareProfile(context),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildProfileHeader(cardColor, borderColor),
              const SizedBox(height: 12),
              
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: supabase.from('friends').stream(primaryKey: ['id']),
                builder: (context, snapshot) {
                  final friendCount = snapshot.hasData ? snapshot.data!.length.toString() : "0";
                  return Row(
                    children: [
                      Expanded(child: _bentoStat("Connections", friendCount, Icons.people_alt_outlined, Colors.greenAccent, cardColor, borderColor)),
                      const SizedBox(width: 12),
                      Expanded(child: _bentoStat("Location", "Manila, PH", Icons.map_outlined, Colors.orangeAccent, cardColor, borderColor)),
                    ],
                  );
                },
              ),
              
              const SizedBox(height: 12),
              _buildContactInfoTile(cardColor, borderColor),
              const SizedBox(height: 12),
              _buildAboutMeCard(cardColor, borderColor),
              const SizedBox(height: 12),
              _buildEditButton(context),
            ],
          ),
        ),
      );
    }

    // --- UI COMPONENTS ---

    Widget _buildProfileHeader(Color bgColor, Color brdrColor) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: brdrColor),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF5E35B1),
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text(myProfile.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text("Computer Science Student", style: TextStyle(color: Color(0xFF0D6EFD), fontSize: 13, letterSpacing: 1.1)),
          ],
        ),
      );
    }

    Widget _buildContactInfoTile(Color bgColor, Color brdrColor) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: brdrColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("CONTACT INFORMATION", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0D6EFD))),
            const SizedBox(height: 15),
            _contactRow(Icons.email_outlined, myProfile.email),
            _contactRow(Icons.phone_android_outlined, myProfile.phone),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _socialIconButton(Icons.facebook, "https://web.facebook.com/iittiiaann"),
                _socialIconButton(Icons.code, "https://github.com/CrSaldua"),
                _socialIconButton(Icons.camera_alt_outlined, "https://www.instagram.com/iittiannn/"),
              ],
            )
          ],
        ),
      );
    }

    Widget _socialIconButton(IconData icon, String url) {
      return InkWell(
        onTap: () => _launchURL(url),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0D6EFD).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF0D6EFD), size: 24),
        ),
      );
    }

    Widget _buildAboutMeCard(Color bgColor, Color brdrColor) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: brdrColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("BIOGRAPHY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0D6EFD))),
            const SizedBox(height: 16),
            Text(myProfile.bio, style: const TextStyle(fontSize: 14, height: 1.6)),
          ],
        ),
      );
    }

    Widget _contactRow(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );

    Widget _bentoStat(String label, String val, IconData icon, Color col, Color bgColor, Color brdrColor) => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: brdrColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: col, size: 24),
          const SizedBox(height: 12),
          Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );

    Widget _buildEditButton(BuildContext context) => ElevatedButton(
      style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0D6EFD),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      onPressed: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
        onUpdate();
      },
      child: const Text("Edit Profile Info"),
    );
  }