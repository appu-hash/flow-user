import 'package:flutter/material.dart';
import 'package:user/Login.dart';
import 'package:user/Signup.dart';
import 'package:user/login.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              // This Expanded + Center pushes everything to the middle of the screen
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center, // Vertical centering
                      crossAxisAlignment:
                          CrossAxisAlignment.center, // Horizontal centering
                      children: [
                        // Logo Circle
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Colors.pink[50],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.pinkAccent.withOpacity(0.2),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.calendar_today_rounded,
                            size: 50,
                            color: Colors.pinkAccent,
                          ),
                        ),
                        const SizedBox(height: 30),
                        const Text(
                          "Your Cycle, Simplified.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Understand your body, track symptoms, or stay connected with your partner.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Side-by-side Selection Boxes
                        Row(
                          children: [
                            // ... inside your Row widget ...

                            // BOX 1: SIGN UP
                            Expanded(
                              child: _buildSelectionCard(
                                context,
                                title: "Sign Up",
                                subtitle: "Track my cycle",
                                icon: Icons.person_add_alt_1_rounded,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const Signup(),
                                    ), // Assumes class name is SignupPage
                                  );
                                },
                              ),
                            ),

                            const SizedBox(width: 16),

                            // BOX 2: PARTNER
                            Expanded(
                              child: _buildSelectionCard(
                                context,
                                title: "Partner",
                                subtitle: "Follow a cycle",
                                icon: Icons.favorite_rounded,
                                onTap: () {},
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Keeps the login link at the very bottom
              Padding(
                padding: const EdgeInsets.only(bottom: 100, top: 5),
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const Login(),
                                    ), // Assumes class name is SignupPage
                                  );
                  },
                  child: const Text(
                    "Already have an account? Log In",
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[200]!, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: Colors.pinkAccent),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}
