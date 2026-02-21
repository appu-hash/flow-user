import 'package:flutter/material.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  // Theme Colors
  final Color primaryPink = const Color(0xFFFF80AB);
  final Color secondaryRose = const Color(0xFFFCE4EC);

  // Mock Data for notifications
  final List<Map<String, dynamic>> notifications = [
    {
      "title": "Cycle Alert",
      "message": "Your period is expected to start in 2 days. Stay prepared!",
      "time": "10m ago",
      "icon": Icons.calendar_month,
      "isRead": false,
    },
    {
      "title": "Hydration Reminder",
      "message": "Time to drink a glass of water to stay hydrated.",
      "time": "2h ago",
      "icon": Icons.water_drop,
      "isRead": false,
    },
    {
      "title": "Health Tip",
      "message": "Gentle yoga can help relieve cramps today.",
      "time": "5h ago",
      "icon": Icons.lightbulb_outline,
      "isRead": true,
    },
    {
      "title": "Daily Log",
      "message": "Don't forget to log your mood and symptoms for today!",
      "time": "Yesterday",
      "icon": Icons.edit_note,
      "isRead": true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Logic to mark all as read
            },
            child: Text("Clear All", style: TextStyle(color: primaryPink)),
          )
        ],
      ),
      body: notifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              itemCount: notifications.length,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemBuilder: (context, index) {
                final item = notifications[index];
                return _buildNotificationItem(item);
              },
            ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: item['isRead'] ? Colors.white : secondaryRose.withOpacity(0.4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: item['isRead'] ? Colors.grey.shade100 : secondaryRose,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item['isRead'] ? Colors.grey.shade200 : primaryPink,
          child: Icon(
            item['icon'],
            color: item['isRead'] ? Colors.grey : Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          item['title'],
          style: TextStyle(
            fontWeight: item['isRead'] ? FontWeight.normal : FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(item['message'], style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 4),
            Text(item['time'], style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          ],
        ),
        trailing: !item['isRead']
            ? Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: primaryPink, shape: BoxShape.circle),
              )
            : null,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: secondaryRose),
          const SizedBox(height: 16),
          const Text("No new notifications", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}