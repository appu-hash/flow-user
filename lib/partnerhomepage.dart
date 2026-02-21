import 'package:flutter/material.dart';
import 'package:user/partnerchat.dart';

class homepage extends StatefulWidget {
  const homepage({super.key});

  @override
  State<homepage> createState() => _homepageState();
}

class _homepageState extends State<homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.favorite_border, color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.indigoAccent, // Using indigo to differentiate from the user app
        elevation: 0,
      ),
      extendBody: true,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Header Section (Status Overview)
            Container(
              height: 250,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.indigoAccent,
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
                      "Partner's Ovulation Phase",
                      style: TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "High Fertility Window",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 2. Horizontal Cards (Support Actions)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                "How to Support",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildActionCard("Buy Flowers", Icons.local_florist, Colors.pinkAccent),
                  _buildActionCard("Water", Icons.water_drop, Colors.blue),
                  _buildActionCard("Heating Pad", Icons.hot_tub, Colors.redAccent),
                  _buildActionCard("Chocolate", Icons.bakery_dining, Colors.brown),
                  _buildActionCard("Massage", Icons.spa, Colors.teal),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 3. Vertical Cards (Insights & Education)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Partner Insights",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            _buildInsightCard(
              "Current Mood",
              "She might feel more energetic and social today.",
              Icons.sentiment_very_satisfied,
              Colors.orange[50]!,
            ),
            _buildInsightCard(
              "Support Tip",
              "Plan a date night or a social outing together.",
              Icons.tips_and_updates,
              Colors.amber[50]!,
            ),
            _buildInsightCard(
              "Science Corner",
              "Estrogen is peaking, which often boosts mood.",
              Icons.biotech,
              Colors.blue[50]!,
            ),
            _buildInsightCard(
              "Reminder",
              "Her period is expected in about 14 days.",
              Icons.calendar_today,
              Colors.purple[50]!,
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      // Matching Bottom Navigation
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [ 
              IconButton(icon: const Icon(Icons.home), onPressed: () {}),
              IconButton(icon: const Icon(Icons.analytics_outlined), onPressed: () {}),
              const SizedBox(width: 40),
              IconButton(icon: const Icon(Icons.book_outlined), onPressed: () {}),
              IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
            ],
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
floatingActionButton: FloatingActionButton(
  backgroundColor: Colors.indigoAccent,
  onPressed: () {
    // This line performs the navigation
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PartnerChat()),
    );
  },
  child: const Icon(Icons.chat_bubble_outline, size: 28, color: Colors.white),
),
    );
  }

  // Action Cards (Horizontal)
  Widget _buildActionCard(String title, IconData icon, Color color) {
    return Container(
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
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Insight Cards (Vertical)
  Widget _buildInsightCard(String title, String subtitle, IconData icon, Color bgColor) {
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
            child: Icon(icon, color: Colors.indigoAccent),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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