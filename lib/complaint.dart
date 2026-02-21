import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Complaint extends StatefulWidget {
  const Complaint({super.key});

  @override
  State<Complaint> createState() => _ComplaintState();
}

class _ComplaintState extends State<Complaint> {
  final TextEditingController _complaintController = TextEditingController();
  final SupabaseClient supabase = Supabase.instance.client;
  bool _isLoading = false;

  Future<void> _submitComplaint() async {
    final content = _complaintController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your complaint")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser?.id;
      await supabase.from('tbl_complaint').insert({
        'complaint_content': content,
        'complaint_date': DateTime.now().toIso8601String(),
        'user_id': userId,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Submitted! Check history for updates.")));
        _complaintController.clear();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FE),
        appBar: AppBar(
          title: const Text("Complaints", style: TextStyle(color: Color(0xFF1B2559), fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.pinkAccent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.pinkAccent,
            tabs: [
              Tab(text: "New Complaint", icon: Icon(Icons.edit_note)),
              Tab(text: "History", icon: Icon(Icons.history)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildFormView(),
            _buildHistoryView(),
          ],
        ),
      ),
    );
  }

  // --- TAB 1: FORM ---
  Widget _buildFormView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("How can we help you?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("Describe your issue and the admin will reply shortly.", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          TextField(
            controller: _complaintController,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: "Enter your complaint here...",
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitComplaint,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Submit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: HISTORY & REPLIES ---
  Widget _buildHistoryView() {
    final userId = supabase.auth.currentUser?.id;

    return StreamBuilder(
      // Real-time stream so the user sees the reply the moment the admin saves it
      stream: supabase
          .from('tbl_complaint')
          .stream(primaryKey: ['complaint_id'])
          .eq('user_id', userId ?? '')
          .order('complaint_date', ascending: false),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!;

        if (data.isEmpty) {
          return const Center(child: Text("You haven't filed any complaints yet."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final complaint = data[index];
            final String? reply = complaint['complaint_reply'];

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(complaint['complaint_date'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        _buildStatusBadge(reply != null),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(complaint['complaint_content'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    
                    if (reply != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Divider(),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.admin_panel_settings, size: 16, color: Colors.blueAccent),
                                SizedBox(width: 5),
                                Text("Reply", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(reply, style: const TextStyle(color: Color(0xFF1B2559))),
                          ],
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusBadge(bool isResolved) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isResolved ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isResolved ? "Resolved" : "Pending",
        style: TextStyle(color: isResolved ? Colors.green : Colors.orange, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  void dispose() {
    _complaintController.dispose();
    super.dispose();
  }
}