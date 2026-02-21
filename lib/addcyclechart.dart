import 'package:flutter/material.dart';
import 'package:user/main.dart';
import 'package:intl/intl.dart'; // Add this to your pubspec.yaml for easier date math

class addcyclechart extends StatefulWidget {
  const addcyclechart({super.key});

  @override
  State<addcyclechart> createState() => _addcyclechartState();
}

class _addcyclechartState extends State<addcyclechart> {
  final TextEditingController _start = TextEditingController();
  final TextEditingController _end = TextEditingController();
  final TextEditingController _cycle_ln = TextEditingController(text: "28"); // Default common cycle

  List<Map<String, dynamic>> cycleData = [];
  bool isLoading = true;
  int eid = 0;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // Helper to handle the automatic 7-day period selection
  Future<void> _selectStartDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      setState(() {
        _start.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        
        // AUTOMATICALLY set End Date to 7 days later (Start + 6 days)
        DateTime autoEndDate = pickedDate.add(const Duration(days: 6));
        _end.text = DateFormat('yyyy-MM-dd').format(autoEndDate);
      });
    }
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);
    try {
      final data = await supabase.from('tbl_cycle').select().order('start_date', ascending: false);
      setState(() {
        cycleData = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> insert() async {
    try {
      DateTime startDate = DateTime.parse(_start.text);
      int cycleDays = int.parse(_cycle_ln.text);

      // CALCULATION: Next Period Start Date
      // Formula: Current Start Date + Cycle Length
      DateTime nextPeriodDate = startDate.add(Duration(days: cycleDays));
      String nextPeriodFormatted = DateFormat('yyyy-MM-dd').format(nextPeriodDate);

      await supabase.from('tbl_cycle').insert({
        'start_date': _start.text,
        'end_date': _end.text,
        'cycle_length': cycleDays,
        'next_period_date': nextPeriodFormatted, // Predicted date for your calendar
      });

      _start.clear();
      _end.clear();
      _cycle_ln.text = "28";
      fetchData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cycle Logged Successfully!"), backgroundColor: Colors.pinkAccent),
      );
    } catch (e) {
      print("Insert Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Log Period", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white, elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Text("Select Start Date", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 10),
                // Custom Date Picker Trigger
                GestureDetector(
                  onTap: () => _selectStartDate(context),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.pinkAccent.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(15)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.water_drop, color: Colors.pinkAccent),
                        const SizedBox(width: 10),
                        Text(_start.text.isEmpty ? "Tap to select date" : _start.text, 
                             style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Manual End Date adjustment
                TextFormField(
                  controller: _end,
                  readOnly: true,
                  onTap: () => _selectManualDate(context, _end),
                  decoration: const InputDecoration(
                    labelText: "Period Ends On (Manually adjust if needed)",
                    prefixIcon: Icon(Icons.calendar_month, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _cycle_ln,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Typical Cycle Length (Days)",
                    prefixIcon: Icon(Icons.loop, color: Colors.orange),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: insert,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text("SAVE DATA", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : ListView.builder(
                  itemCount: cycleData.length,
                  itemBuilder: (context, index) {
                    final item = cycleData[index];
                    return ListTile(
                      title: Text("Period: ${item['start_date']} to ${item['end_date']}"),
                      subtitle: Text("Next predicted: ${item['next_period_date'] ?? 'N/A'}", 
                                     style: const TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
                    );
                  }
                ),
          )
        ],
      ),
    );
  }

  Future<void> _selectManualDate(BuildContext context, TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() => controller.text = DateFormat('yyyy-MM-dd').format(picked));
    }
  }
}