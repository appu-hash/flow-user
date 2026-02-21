import 'package:flutter/material.dart';

class Reminder extends StatefulWidget {
  const Reminder({super.key});

  @override
  State<Reminder> createState() => _ReminderState();
}

class _ReminderState extends State<Reminder> {
  // Mock data for reminders
  final List<Map<String, String>> _reminders = [
    {
      "title": "Monthly Health Checkup",
      "time": "09:00 AM",
      "target": "All Users",
      "status": "Active"
    },
    {
      "title": "Log Daily Symptoms",
      "time": "08:00 PM",
      "target": "Premium Users",
      "status": "Scheduled"
    },
    {
      "title": "Cycle Start Alert",
      "time": "07:30 AM",
      "target": "Trial Users",
      "status": "Active"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      backgroundColor: const Color(0xFFF4F7FE),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReminderDialog(),
        backgroundColor: Colors.pinkAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("New Reminder", style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 30),
            _buildSectionTitle("Active Reminders"),
            const SizedBox(height: 15),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _reminders.length,
              itemBuilder: (context, index) {
                final item = _reminders[index];
                return _buildReminderCard(item);
              },
            ),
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
            const Icon(Icons.notifications_active_outlined, color: Colors.orangeAccent, size: 30),
            const SizedBox(width: 10),
            Text(
              "Reminders & Alerts",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1B2559),
              ),
            ),
          ],
        ),
        const Text("Schedule and manage automated system notifications",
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

  Widget _buildReminderCard(Map<String, String> reminder) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.orangeAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.alarm, color: Colors.orangeAccent),
        ),
        title: Text(reminder['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Time: ${reminder['time']} • Target: ${reminder['target']}"),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: reminder['status'] == "Active" ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            reminder['status']!,
            style: TextStyle(
              color: reminder['status'] == "Active" ? Colors.green : Colors.blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _showAddReminderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Create New Reminder"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TextField(decoration: InputDecoration(labelText: "Reminder Title")),
            const SizedBox(height: 10),
            const TextField(decoration: InputDecoration(labelText: "Target Group (e.g., All Users)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            child: const Text("Schedule", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}