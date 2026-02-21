import 'package:flutter/material.dart';
import 'package:user/complaint.dart';
import 'package:url_launcher/url_launcher.dart';

class Help extends StatefulWidget {
  const Help({super.key});

  @override
  State<Help> createState() => _HelpState();
}

class _HelpState extends State<Help> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Help & Support",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // --- HEADER ILLUSTRATION ---
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.pink[50],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent_rounded, size: 50, color: Colors.pinkAccent),
            ),
            const SizedBox(height: 20),
            const Text(
              "How can we help you?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Search our FAQs or contact support.",
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),

            // --- QUICK ACTION CARDS ---
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Row(
    children: [
      // Complaints Button
      Expanded(
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 243, 33, 33),
            foregroundColor: Colors.white, // Icon and Text color
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Complaint()),
            );
          },
          icon: const Icon(Icons.report_problem_outlined),
          label: const Text("Complaints"),
        ),
      ),
      
      const SizedBox(width: 15),

      // Email Us Button
      Expanded(
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.pinkAccent,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    onPressed: () async {
      // 1. Define the email details
      final Uri emailLaunchUri = Uri(
        scheme: 'mailto',
        path: 'abcdlog24@gmail.com',
        queryParameters: {
          'subject': 'Support Request', // Optional: adds a subject line
        },
      );

      // 2. Attempt to launch the app
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        // Fallback if the mail app can't be opened
        debugPrint('Could not launch email app');
      }
    },
    icon: const Icon(Icons.email_outlined),
    label: const Text("Email Us"),
  ),
),
    ],
  ),
),

            const SizedBox(height: 30),

            // --- FAQ SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Frequently Asked Questions",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  _buildFAQTile("How do I sync my partner's app?", "Go to settings and share your unique sync code with your partner."),
                  _buildFAQTile("Is my data private?", "Yes, your cycle data is encrypted and never shared with third parties."),
                  _buildFAQTile("How accurate is the prediction?", "The more you track, the more accurate the AI becomes at predicting your next cycle."),
                  _buildFAQTile("How do I contact the medical team?", "Use the 'Email Us' button above for non-urgent medical queries."),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildQuickAction(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQTile(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        title: Text(
          question,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: TextStyle(color: Colors.grey[600], height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}