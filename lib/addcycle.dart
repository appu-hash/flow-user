import 'package:flutter/material.dart';
import 'package:user/main.dart';

class addcycle extends StatefulWidget {
  const addcycle({super.key});

  @override
  State<addcycle> createState() => _addcycleState();
}

class _addcycleState extends State<addcycle> {
  final TextEditingController _start = TextEditingController();
  final TextEditingController _end = TextEditingController();
  final TextEditingController _cycle_ln = TextEditingController();

  // 1. Add these variables
  List<Map<String, dynamic>> cycleData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData(); // Fetch data when the page loads
  }

  // 2. Fetch function
  Future<void> fetchData() async {
    setState(() => isLoading = true);
    try {
      final data = await supabase.from('tbl_cycle').select();
      setState(() {
        cycleData = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print("Fetch Error: $e");
    }
  }

  Future<void> insert() async {
    try {
      String start = _start.text;
      String end = _end.text;
      String cycle = _cycle_ln.text;

      if (start.isEmpty || end.isEmpty) return;

      await supabase.from('tbl_cycle').insert({
        'start_date': start,
        'end_date': end,
        'cycle_length': cycle,
      });

      _start.clear();
      _end.clear();
      _cycle_ln.clear();
      fetchData(); // 3. Refresh list after insert
    } catch (e) {
      print("Insert Error: $e");
    }
  }
  int eid = 0; // Global variable to hold the edit id
  Future<void> edit(int eid) async {
    try {
      String start = _start.text;
      String end = _end.text;
      String cycle = _cycle_ln.text;

      if (start.isEmpty || end.isEmpty) return;

      await supabase.from('tbl_cycle').update({
        'start_date': start,
        'end_date': end,
        'cycle_length': cycle,
      }).eq('cycle_id', eid);

      _start.clear();
      _end.clear();
      _cycle_ln.clear();
      fetchData(); // Refresh list after edit
    } catch (e) {
      print("Edit Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      // Changed body structure to allow the list to show below the form
      body: Column(
        children: [
          // Form Section
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              children: [
                const Text("ADD YOUR CYCLE", style: TextStyle(fontSize: 30)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _start,
                  readOnly: true,
                  onTap: () => _selectDate(context, _start),
                  decoration: const InputDecoration(
                    label: Text("Start Date"),
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _end,
                  readOnly: true,
                  onTap: () => _selectDate(context, _end),
                  decoration: const InputDecoration(
                    label: Text("End Date"),
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _cycle_ln,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    label: Text("Cycle Length"),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                  if (eid == 0) {
                    insert();
                  } else {
                    edit(eid);
                    eid = 0;
                  }
                 },
                  
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  child: const Text(
                    "SUBMIT",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const Divider(thickness: 2),
          // 4. Data Display Section
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : cycleData.isEmpty
                ? const Center(child: Text("No cycle records found"))
                : ListView.builder(
                    itemCount: cycleData.length,
                    itemBuilder: (context, index) {
                      final item = cycleData[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.reorder),
                          title: Text("Length: ${item['cycle_length']} days"),
                          subtitle: Text(
                            "${item['start_date']} to ${item['end_date']}",
                          ),
                          trailing: Row(
                            mainAxisSize:
                                MainAxisSize.min, // THIS PREVENTS THE CRASH
                            children: [
                              IconButton(
                                onPressed: () {
                                  
                                      eid=item['cycle_id'];
                                      _start.text=item['start_date'];
                                      _end.text=item['end_date'];
                                      _cycle_ln.text=item['cycle_length'].toString();
                                  },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  await supabase
                                      .from('tbl_cycle')
                                      .delete()
                                      .eq('cycle_id', item['cycle_id']);
                                  fetchData();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Helper method to keep date picking clean
  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      controller.text = pickedDate.toString().split(' ')[0];
    }
  }
}
