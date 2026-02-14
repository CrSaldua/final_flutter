import 'package:flutter/material.dart';
import '../main.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // --- Helper: Show SnackBar ---
  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // FIXED SIZE/SHAPE
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- Logic: Delete Confirmation ---
  void _confirmDelete(Map<String, dynamic> friend) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Connection?"),
        content: Text("Are you sure you want to remove ${friend['first_name']}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Keep")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await supabase.from('friends').delete().eq('id', friend['id']);
              _showFeedback("Connection removed");
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- Logic: Add Friend ---
  void _addFriend(BuildContext context) {
    final firstController = TextEditingController();
    final lastController = TextEditingController();
    final bioController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Connection"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstController,
                autofocus: true,
                decoration: const InputDecoration(labelText: "First Name"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: lastController,
                decoration: const InputDecoration(labelText: "Last Name"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Bio"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (firstController.text.isNotEmpty && lastController.text.isNotEmpty) {
                try {
                  await supabase.from('friends').insert({
                    'first_name': firstController.text.trim(),
                    'last_name': lastController.text.trim(),
                    'bio': bioController.text.trim(),
                  });
                  if (mounted) {
                    Navigator.pop(context);
                    _showFeedback("Added ${firstController.text} successfully!");
                  }
                } catch (e) {
                  _showFeedback("Error adding connection", isError: true);
                }
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Connections"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _addFriend(context),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search connections...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = "");
                        })
                    : null,
                filled: true,
                fillColor: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('friends').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final allFriends = snapshot.data!;
          final filteredFriends = allFriends.where((friend) {
            final fullName = "${friend['first_name']} ${friend['last_name']}".toLowerCase();
            return fullName.contains(_searchQuery);
          }).toList();

          if (filteredFriends.isEmpty) {
            return Center(child: Text(_searchQuery.isEmpty ? "No connections yet." : "No results found."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredFriends.length,
            itemBuilder: (context, i) {
              final friend = filteredFriends[i];
              final fName = friend['first_name'] ?? "";
              final lName = friend['last_name'] ?? "";

              return Card(
                color: cardColor,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF0D6EFD).withOpacity(0.1),
                    child: Text(
                      "${fName.isNotEmpty ? fName[0] : ""}${lName.isNotEmpty ? lName[0] : ""}".toUpperCase(),
                      style: const TextStyle(color: Color(0xFF0D6EFD), fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text("$fName $lName", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(friend['bio'] ?? "No bio", maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => _confirmDelete(friend),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}