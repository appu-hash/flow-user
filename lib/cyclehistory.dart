import 'package:flutter/material.dart';

class Cyclehistory extends StatefulWidget {
  const Cyclehistory({super.key});

  @override
  State<Cyclehistory> createState() => _CyclehistoryState();
}

class _CyclehistoryState extends State<Cyclehistory> {
  // Mock data representing a history of cycles
  final List<Map<String, dynamic>> _history = [
    {
      "month": "January 2026",
      "duration": "5 Days",
      "cycleLength": "28 Days",
      "startDate": "Jan 12",
      "symptoms": "Mild Cramps",
      "intensity": "Moderate",
    },
    {
      "month": "December 2025",
      "duration": "6 Days",
      "cycleLength": "30 Days",
      "startDate": "Dec 15",
      "symptoms": "Headache, Fatigue",
      "intensity": "Heavy",
    },
    {
      "month": "November 2025",
      "duration": "5 Days",
      "cycleLength": "29 Days",
      "startDate": "Nov 16",
      "symptoms": "None",
      "intensity": "Light",
    },
  ];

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
            _buildSummaryRow(),
            const SizedBox(height: 30),
            _buildSectionTitle("Monthly Records"),
            const SizedBox(height: 15),
            _buildTimelineList(),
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
            const Icon(Icons.history_outlined, color: Colors.pinkAccent, size: 30),
            const SizedBox(width: 10),
            Text(
              "Cycle History",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1B2559),
              ),
            ),
          ],
        ),
        const Text("Review past cycle patterns and recorded symptoms",
            style: TextStyle(color: Colors.grey, fontSize: 16)),
      ],
    );
  }

  // Quick stats row at the top
  Widget _buildSummaryRow() {
    return Row(
      children: [
        _buildMiniStat("Avg. Duration", "5.4 Days", Colors.blue),
        const SizedBox(width: 20),
        _buildMiniStat("Avg. Cycle", "29 Days", Colors.purple),
      ],
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B2559)),
    );
  }

  Widget _buildTimelineList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final item = _history[index];
        return IntrinsicHeight(
          child: Row(
            children: [
              // Timeline line and dot
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(color: Colors.pinkAccent, shape: BoxShape.circle),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: index == _history.length - 1 ? Colors.transparent : Colors.grey.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              // Content Card
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item['month'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(item['startDate'], style: const TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const Divider(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailColumn("Duration", item['duration']),
                          _buildDetailColumn("Cycle", item['cycleLength']),
                          _buildDetailColumn("Intensity", item['intensity']),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text("Symptoms: ${item['symptoms']}", 
                          style: TextStyle(color: Colors.grey[600], fontSize: 13, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B2559))),
      ],
    );
  }
}