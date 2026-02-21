import 'package:flutter/material.dart';
import 'package:user/main.dart'; 
import 'package:intl/intl.dart'; 

class UserFeedback extends StatefulWidget {
  const UserFeedback({super.key});

  @override
  State<UserFeedback> createState() => _UserFeedbackState();
}

class _UserFeedbackState extends State<UserFeedback> {
  final TextEditingController _feedbackController = TextEditingController();
  bool _isLoading = false;

  // --- DELETE FUNCTION (Updated to use feedback_id) ---
  Future<void> deleteFeedback(dynamic feedbackId) async {
    try {
      await supabase.from('tbl_feedback').delete().eq('feedback_id', feedbackId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Deleted!")));
        setState(() {}); // Refresh the list
      }
    } catch (e) {
      debugPrint("Delete Error: $e");
    }
  }

  // --- EDIT DIALOG (Updated to use feedback_id) ---
  void showEditDialog(Map<String, dynamic> feedback) {
    final editController = TextEditingController(text: feedback['feedback_content']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Feedback"),
        content: TextField(
          controller: editController, 
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              try {
                await supabase.from('tbl_feedback').update({
                  'feedback_content': editController.text
                }).eq('feedback_id', feedback['feedback_id']);
                
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {});
                }
              } catch (e) {
                debugPrint("Update Error: $e");
              }
            },
            child: const Text("Update"),
          )
        ],
      ),
    );
  }

  Future<void> insert() async {
    String feedbackText = _feedbackController.text.trim();
    if (feedbackText.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser?.id;
      final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

      if (userId != null) {
        await supabase.from('tbl_feedback').insert({
          'user_id': userId,
          'feedback_content': feedbackText,
          'feedback_date': todayDate,
        });
        _feedbackController.clear();
        setState(() {}); // Refresh the list
      }
    } catch (e) {
      debugPrint("Supabase Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Feedback Management", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, 
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Input Section
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                TextFormField(
                  controller: _feedbackController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Tell us what you think...",
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                _isLoading 
                  ? const CircularProgressIndicator(color: Colors.pinkAccent) 
                  : ElevatedButton(
                      onPressed: insert,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        minimumSize: const Size(double.infinity, 45)
                      ),
                      child: const Text("SUBMIT", style: TextStyle(color: Colors.white)),
                    ),
              ],
            ),
          ),
          
          const Divider(thickness: 1, indent: 20, endIndent: 20),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text("Your Feedback History", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
          
          // Data Table Section
         Expanded(
  child: FutureBuilder<List<Map<String, dynamic>>>(
    // Note: Verify if 'user_id' in Supabase is a UUID or Text
    future: supabase
        .from('tbl_feedback')
        .select()
        .eq('user_id', supabase.auth.currentUser!.id)
        .order('created_at', ascending: false),
    builder: (context, snapshot) {
      // 1. Check for Errors (This will tell you if RLS or Column names are wrong)
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red)),
          ),
        );
      }

      // 2. While loading
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator(color: Colors.pinkAccent));
      }

      // 3. If data is empty
      if (!snapshot.hasData || snapshot.data!.isEmpty) {
        return const Center(child: Text("No feedback history found."));
      }

      final data = snapshot.data!;

      // 4. Show the Table
      return SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.pink[50]),
            columns: const [
              DataColumn(label: Text('Sl No.')),
              DataColumn(label: Text('Feedback')),
              DataColumn(label: Text('Actions')),
            ],
            rows: List.generate(data.length, (index) {
              final item = data[index];
              return DataRow(cells: [
                DataCell(Text((index + 1).toString())),
                DataCell(SizedBox(
                  width: 180,
                  child: Text(item['feedback_content'] ?? "", overflow: TextOverflow.ellipsis),
                )),
                DataCell(Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                      onPressed: () => showEditDialog(item),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => deleteFeedback(item['feedback_id']),
                    ),
                  ],
                )),
              ]);
            }),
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
}