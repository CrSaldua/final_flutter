import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for inputFormatters
import '../main.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // GlobalKey to track the form state
  final _formKey = GlobalKey<FormState>();

  late TextEditingController n, b, e, p;

  @override
  void initState() {
    super.initState();
    n = TextEditingController(text: myProfile.name);
    b = TextEditingController(text: myProfile.bio);
    e = TextEditingController(text: myProfile.email);
    p = TextEditingController(text: myProfile.phone);
  }

  // UPDATED FEEDBACK STYLE
  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Helper method for Email Validation
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  void dispose() {
    n.dispose();
    b.dispose();
    e.dispose();
    p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "PERSONAL INFORMATION",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D6EFD),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 20),

              // Full Name Field
              TextFormField(
                controller: n,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return "Please enter your name";
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Email Field
              TextFormField(
                controller: e,
                decoration: const InputDecoration(
                  labelText: "Email Address",
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) return "Email cannot be empty";
                  if (!_isValidEmail(value)) return "Enter a valid email address";
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Phone Field (FIXED: Only accepts numbers)
              TextFormField(
                controller: p,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  prefixIcon: Icon(Icons.phone_android_outlined),
                  border: OutlineInputBorder(),
                  hintText: "e.g. 09123456789",
                ),
                keyboardType: TextInputType.phone,
                // inputFormatters is the secret sauce to block letters
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11), // Limits to 11 digits
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) return "Phone number is required";
                  if (value.length < 10) return "Enter a valid phone number";
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Bio Field
              TextFormField(
                controller: b,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Short Bio",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return "Bio cannot be empty";
                  if (value.length < 10) return "Tell us a bit more about yourself";
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // Save Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: const Color(0xFF0D6EFD),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    setState(() {
                      myProfile.name = n.text.trim();
                      myProfile.bio = b.text.trim();
                      myProfile.email = e.text.trim();
                      myProfile.phone = p.text.trim();
                    });

                    // UPDATED TO USE THE HELPER
                    _showFeedback("Profile updated successfully!");

                    Navigator.pop(context);
                  }
                },
                child: const Text(
                  "Save All Changes",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}