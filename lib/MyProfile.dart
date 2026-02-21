import 'package:flutter/material.dart';
import 'package:user/Feedback.dart';
import 'package:user/Login.dart';
import 'package:user/cyclehistory.dart';
import 'package:user/help.dart';
import 'package:user/main.dart';
import 'package:user/Editprofile.dart';
import 'package:user/privacy.dart';
import 'package:user/reminder.dart'; // Make sure to import your Edit Profile page

class Myprofile extends StatefulWidget {
  const Myprofile({super.key});

  @override
  State<Myprofile> createState() => _MyprofileState();
}

class _MyprofileState extends State<Myprofile> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId != null) {
        final data = await supabase
            .from('tbl_user')
            .select()
            .eq('user_id', userId)
            .single();

        setState(() {
          userData = data;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error fetching profile: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : userData == null
          ? const Center(child: Text("User profile not found"))
          : Column(
              children: [
                // --- HEADER SECTION (From your sketch) ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color:
                        Colors.grey[200], // Light grey background like a card
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      // Profile Circle
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.pinkAccent,
                        child: Text(
                          userData!['user_name'][0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 25,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Name and Contact Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userData!['user_name'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              userData!['user_contact'],
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Edit Icon
                      IconButton(
                        icon: const Icon(Icons.edit_note_outlined, size: 30),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Editprofile(),
                            ),
                          ).then((_) => fetchData()); // Refresh on return
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // --- LIST ITEMS SECTION (The horizontal lines in your sketch) ---
               GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Cyclehistory()),
                    );
                  },
                  child: _buildMenuRow(
                    Icons.history_outlined,
                    "Cycle History",
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Reminder()),
                    );
                  },
                  child: _buildMenuRow(
                    Icons.alarm_outlined,
                    "Reminders & Alerts",
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const UserFeedback()),
                    );
                  },
                  child: _buildMenuRow(
                    Icons.feedback_outlined,
                    "Feedback",
                  ),
                ),
                
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Privacy()),
                    );
                  },
                  child: _buildMenuRow(
                    Icons.security_outlined,
                    "Privacy & Security",
                  ),
                ),

                // 2. Corrected Help Row
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Help()),
                    );
                  },
                  child: _buildMenuRow(
                    Icons.help_outline_rounded,
                    "Help & Support",
                  ),
                ),
                
                const Spacer(), // Pushes logout to bottom
                // --- LOGOUT BUTTON (Bottom of your sketch) ---
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: InkWell(
                    onTap: () async {
                      await supabase.auth.signOut();
                      if (mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Login(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                    child: Container(
                      width: 120,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, size: 18),
                          SizedBox(width: 8),
                          Text("Logout"),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // Helper widget for the list items
  Widget _buildMenuRow(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.pinkAccent.withOpacity(0.7)),
          const SizedBox(width: 20),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }
}
