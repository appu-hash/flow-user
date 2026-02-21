import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user/main.dart';

class Editprofile extends StatefulWidget {
  const Editprofile({super.key});

  @override
  State<Editprofile> createState() => _EditprofileState();
}

class _EditprofileState extends State<Editprofile> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool isLoading = true;

  // Theme Colors
  final Color primaryPink = const Color(0xFFFF80AB); // Soft Pink
  final Color secondaryRose = const Color(0xFFFCE4EC); // Very Light Rose

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
  try {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final data = await supabase
        .from('tbl_user')
        .select()
        .eq('user_id', userId)
        .single();

    _nameController.text = data['user_name'] ?? '';
    _contactController.text = data['user_contact'] ?? '';
    _emailController.text = data['user_email'] ?? '';

  } catch (e) {
    debugPrint(e.toString());
  } finally {
    // ✅ Only UI state here
    if (mounted) {
      setState(() => isLoading = false);
    }
  }
}

Future<void> _updateProfile() async {
    setState(() => isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final userId = user.id;
      final newEmail = _emailController.text.trim();
      final oldEmail = user.email;

      // 1. Update Supabase Auth Email
      // Note: If "Confirm email change" is ON in Supabase, 
      // the Auth email won't change until the user verifies the link.
      if (newEmail.isNotEmpty && newEmail != oldEmail) {
        await supabase.auth.updateUser(
          UserAttributes(email: newEmail),
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Confirmation email sent! Please verify your new email."),
              backgroundColor: Colors.orangeAccent,
            ),
          );
        }
      }

      // 2. Update Database Table
      // We update the table immediately so your UI shows the "intended" email.
      await supabase.from('tbl_user').update({
        'user_name': _nameController.text.trim(),
        'user_contact': _contactController.text.trim(),
        'user_email': newEmail,
      }).eq('user_id', userId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Profile Details Updated 💖"),
          backgroundColor: primaryPink,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primaryPink))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Avatar with soft pink glow
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: secondaryRose,
                        child: Icon(
                          Icons.person,
                          size: 55,
                          color: primaryPink,
                        ),
                      ),
                     
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Stylized Input Fields
                  _buildTrackField(
                    controller: _nameController,
                    label: "Full Name",
                    icon: Icons.face_retouching_natural,
                  ),
                  const SizedBox(height: 20),
                  _buildTrackField(
                    controller: _contactController,
                    label: "Contact Number",
                    icon: Icons.phone_iphone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  _buildTrackField(
                    controller: _emailController,
                    label: "Email Address",
                    icon: Icons.alternate_email,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 50),

                  // Soft rounded Save Button
                  ElevatedButton(
                    onPressed: _updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(Colors.pinkAccent.value),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 55),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "SAVE CHANGES",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  // Helper UI for the Period App theme inputs
  Widget _buildTrackField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: primaryPink),
        filled: true,
        fillColor: secondaryRose.withOpacity(0.3),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: secondaryRose),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: primaryPink),
        ),
      ),
    );
  }
}
