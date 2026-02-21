import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SymptomPage extends StatefulWidget {
  const SymptomPage({super.key});

  @override
  State<SymptomPage> createState() => _SymptomPageState();
}

class _SymptomPageState extends State<SymptomPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  
  // Track selected ratings in memory: {symptom_id: rating}
  final Map<int, int> _selectedRatings = {};

  String get _currentUserId => supabase.auth.currentUser?.id ?? "";

  // Show the rating popup exactly like the image
  void _showRatingPopup(BuildContext context, Map<String, dynamic> symptom, Offset offset) {
    int localRating = _selectedRatings[symptom['symptom_id']] ?? 0;

    showDialog(
      context: context,
      barrierColor: Colors.transparent, // Keeps the background visible
      builder: (context) => Stack(
        children: [
          Positioned(
            left: offset.dx - 40,
            top: offset.dy - 60, // Position it above the clicked icon
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(4, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedRatings[symptom['symptom_id']] = index + 1);
                        Navigator.pop(context);
                      },
                      child: Icon(
                        Icons.star,
                        color: index < localRating ? Colors.pink : Colors.grey[300],
                        size: 28,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAllSymptoms() async {
    if (_selectedRatings.isEmpty) return;

    final List<Map<String, dynamic>> logs = _selectedRatings.entries.map((e) {
      return {
        'symptom_id': e.key,
        'rating': e.value,
        'user_id': _currentUserId,
        'created_at': DateTime.now().toIso8601String(),
      };
    }).toList();

    try {
      await supabase.from('tbl_symptom_log').insert(logs);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Symptoms Saved!")));
    } catch (e) {
      debugPrint("Error saving: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEF7F5), // Light peach background
      appBar: AppBar(
        title: const Text("Add Symptom", style: TextStyle(color: Colors.black54)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const CloseButton(color: Colors.black),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.edit, color: Colors.black))],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase.from('tbl_symptom').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // Grouping logic
          final data = snapshot.data!;
          final Map<String, List<Map<String, dynamic>>> categories = {};
          for (var item in data) {
            final cat = item['category'] ?? 'Recent';
            categories.putIfAbsent(cat, () => []).add(item);
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: categories.entries.map((entry) {
                    return _buildCategorySection(entry.key, entry.value);
                  }).toList(),
                ),
              ),
              _buildBottomButton(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCategorySection(String title, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.8,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final id = item['symptom_id'];
              final isSelected = _selectedRatings.containsKey(id);

              return GestureDetector(
                onTapDown: (details) => _showRatingPopup(context, item, details.globalPosition),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFF4E6),
                        border: isSelected ? Border.all(color: Colors.orange, width: 2) : null,
                      ),
                      child: Text(item['symptom_emoji'] ?? '✨', style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(height: 5),
                    Text(item['symptom_name'] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                    if (isSelected) 
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_selectedRatings[id]!, (i) => const Icon(Icons.star, size: 8, color: Colors.orange)),
                      )
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveAllSymptoms,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF5A8D),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        child: const Text("Save", style: TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }
}