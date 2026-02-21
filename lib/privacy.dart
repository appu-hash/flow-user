import 'package:flutter/material.dart';

class Privacy extends StatefulWidget {
  const Privacy({super.key});

  @override
  State<Privacy> createState() => _PrivacyState();
}

class _PrivacyState extends State<Privacy> {
  // Mock states for security toggles
  bool _twoFactorAuth = true;
  bool _dataEncryption = true;
  bool _activityLogging = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 30),
            
            // Security Section
            _buildSectionTitle("Security Settings"),
            const SizedBox(height: 15),
            _buildSecurityCard([
              _buildToggleTile(
                "Two-Factor Authentication",
                "Enable an extra layer of security for admin logins",
                Icons.vibration,
                _twoFactorAuth,
                (val) => setState(() => _twoFactorAuth = val),
              ),
              const Divider(height: 1),
              _buildToggleTile(
                "Data Encryption",
                "Encrypt all user-sensitive data in the database",
                Icons.lock_outline,
                _dataEncryption,
                (val) => setState(() => _dataEncryption = val),
              ),
              const Divider(height: 1),
              _buildToggleTile(
                "Activity Logging",
                "Record all admin actions for audit purposes",
                Icons.history_toggle_off,
                _activityLogging,
                (val) => setState(() => _activityLogging = val),
              ),
            ]),

            const SizedBox(height: 30),

            // Privacy Section
            _buildSectionTitle("Access Control"),
            const SizedBox(height: 15),
            _buildSecurityCard([
              _buildActionTile("API Keys", "Manage system integration keys", Icons.key),
              const Divider(height: 1),
              _buildActionTile("Password Policy", "Set minimum complexity requirements", Icons.password),
              const Divider(height: 1),
              _buildActionTile("Admin Roles", "Configure permission levels", Icons.admin_panel_settings),
            ]),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.security, color: Colors.blueAccent, size: 30),
            const SizedBox(width: 10),
            Text(
              "Privacy & Security",
              style: TextStyle(
                fontSize: 28, 
                fontWeight: FontWeight.bold, 
                color: Color(0xFF1B2559)
              ),
            ),
          ],
        ),
        const Text("Manage system protection and data privacy protocols", 
            style: TextStyle(color: Colors.grey, fontSize: 16)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B2559)),
    );
  }

  Widget _buildSecurityCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20)],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildToggleTile(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      leading: CircleAvatar(
        backgroundColor: Colors.blue.withOpacity(0.1),
        child: Icon(icon, color: Colors.blue, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.pinkAccent,
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      leading: CircleAvatar(
        backgroundColor: Colors.grey.withOpacity(0.1),
        child: Icon(icon, color: Colors.grey[700], size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () {
        // Handle navigation or action
      },
    );
  }
}