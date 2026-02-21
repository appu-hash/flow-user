import 'package:flutter/material.dart';
import 'package:user/MyProfile.dart';
import 'package:user/addcycle.dart';
import 'package:user/addcyclechart.dart';
import 'package:user/calender.dart';
import 'package:user/chat.dart';
import 'package:user/excersice.dart';
import 'package:user/moodlog.dart';
import 'package:user/notification.dart';
import 'package:user/symptom.dart';
import 'package:user/water.dart'; // Ensure this matches your water.dart file name

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.account_circle, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Myprofile()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationPage(),
                ),
              );
            },
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
      ),
      extendBody: true,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Header Section
            Container(
              height: 250,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.pinkAccent,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: SafeArea(
                
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Day 12",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        
                      ),
                    ),
                    const Text(
                      "Ovulation Phase",
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, 
                        foregroundColor: Colors.pinkAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        "Period Starts",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
 
            // 2. Horizontal Cards (Loggers)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                "Quick Log",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildHorizontalCard(
                    context,
                    "Mood",
                    Icons.emoji_emotions_outlined,
                    Colors.orange,
                    const Moodlog(),
                  ),
                  // Updated Symptoms Card to navigate to Water page
                  _buildHorizontalCard(
                    context,
                    "Symptoms",
                    Icons.medical_services_outlined,
                    Colors.redAccent,
                    const SymptomPage(), // Ensure this matches your symptom.dart file name
                    
                  ),
                  _buildHorizontalCard(
                    context,
                    "Water",
                    Icons.water_drop_outlined,
                    Colors.blue,
                    const Water(),
                  ),
                  _buildHorizontalCard(
                    context,
                    "Sleep",
                    Icons.bedtime_outlined,
                    Colors.indigo,
                    null,
                  ),
                  _buildHorizontalCard(
                    context,
                    "Exercise",
                    Icons.fitness_center,
                    Colors.green,
                    const Excersice(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 3. Vertical Cards
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Today's Insights",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            _buildVerticalCard(
              "Fertility Window",
              "You are in your peak fertility period.",
              Icons.favorite,
              Colors.pink[50]!,
            ),
            _buildVerticalCard(
              "Health Tip",
              "Zinc-rich foods support progesterone production.",
              Icons.lightbulb_outline,
              Colors.amber[50]!,
            ),
            _buildVerticalCard(
              "Daily Summary",
              "You've logged 3 symptoms today.",
              Icons.assignment_outlined,
              Colors.blue[50]!,
            ),
            _buildVerticalCard(
              "Community",
              "Cycle-syncing workouts discussions.",
              Icons.people_outline,
              Colors.purple[50]!,
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.volunteer_activism),
                onPressed: () {},
              ),
              IconButton(icon: const Icon(Icons.bar_chart), onPressed: () {}),
              const SizedBox(width: 40),
              IconButton(
                icon: const Icon(Icons.calendar_month),
                onPressed: () {
                  Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const Calender()),
                              ).then((_) => ()); 
                },
              ),
              IconButton(
                icon: const Icon(Icons.message_rounded),
                onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const Chat()),
                              ).then((_) => ()); // Refresh on return
                            },
              ),
            ],
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        onPressed: () {
                                Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const addcyclechart()),
                              ).then((_) => ()); 
        },
        child: const Icon(Icons.add, size: 30, color: Colors.white),
      ),
    );
  }

  // --- UPDATED Horizontal Card Helper ---
  Widget _buildHorizontalCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget? destination,
  ) {
    return GestureDetector(
      onTap: () {
        if (destination != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        }
      },
      child: Container(
        width: 110,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalCard(
    String title,
    String subtitle,
    IconData icon,
    Color bgColor,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(icon, color: Colors.pinkAccent),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
