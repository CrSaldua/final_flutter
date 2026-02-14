import 'package:flutter/material.dart';
import '../main.dart'; 

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _formKey = GlobalKey<FormState>();

  // --- Helper: Show SnackBar feedback ---
  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green[700], // MATCHED COLOR
        behavior: SnackBarBehavior.floating, 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // MATCHED SHAPE
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- Logic: Confirm Delete ---
  void _confirmDelete(Map<String, dynamic> project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Project?"),
        content: Text("Are you sure you want to remove '${project['title']}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await supabase.from('projects').delete().eq('id', project['id']);
                _showFeedback("Project deleted successfully");
              } catch (e) {
                _showFeedback("Error deleting project", isError: true);
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showProjectDialog({Map<String, dynamic>? project}) {
    final isEditing = project != null;
    final titleController = TextEditingController(text: isEditing ? project['title'] : "");
    final descController = TextEditingController(text: isEditing ? project['description'] : "");
    final techController = TextEditingController(text: isEditing ? project['tech_stack'] : "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? "Edit Project" : "Add New Project"),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Project Title *"),
                  validator: (v) => v!.isEmpty ? "Enter a title" : null,
                ),
                TextFormField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: "Description *"),
                  maxLines: 2,
                  validator: (v) => v!.isEmpty ? "Enter a description" : null,
                ),
                TextFormField(
                  controller: techController,
                  decoration: const InputDecoration(labelText: "Tech Stack *"),
                  validator: (v) => v!.isEmpty ? "Enter tech used" : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final projectData = {
                  'title': titleController.text.trim(),
                  'description': descController.text.trim(),
                  'tech_stack': techController.text.trim(),
                };

                try {
                  if (isEditing) {
                    await supabase.from('projects').update(projectData).eq('id', project['id']);
                    _showFeedback("Project updated successfully!"); 
                  } else {
                    await supabase.from('projects').insert(projectData);
                    _showFeedback("New project created successfully!");
                  }
                  if (mounted) Navigator.pop(context);
                } catch (e) {
                  if (mounted) _showFeedback("Error: ${e.toString()}", isError: true);
                }
              }
            },
            child: Text(isEditing ? "Update" : "Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor = isDark ? Colors.white10 : Colors.black12;

    return Scaffold(
      appBar: AppBar(title: const Text("My Projects"), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0D6EFD),
        onPressed: () => _showProjectDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('projects').stream(primaryKey: ['id']).order('created_at'),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Connection Error"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final projects = snapshot.data!;
          if (projects.isEmpty) return const Center(child: Text("No projects found."));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            itemBuilder: (context, i) {
              final project = projects[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(project['title'] ?? "", 
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_note, color: Colors.blue, size: 28),
                              onPressed: () => _showProjectDialog(project: project),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                              onPressed: () => _confirmDelete(project),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(project['description'] ?? "", style: const TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D6EFD).withOpacity(0.1), 
                        borderRadius: BorderRadius.circular(8)
                      ),
                      child: Text(project['tech_stack'] ?? "", 
                        style: const TextStyle(color: Color(0xFF0D6EFD), fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}