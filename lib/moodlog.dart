import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Moodlog extends StatefulWidget {
  const Moodlog({super.key});

  @override
  State<Moodlog> createState() => _MoodlogState();
}

class _MoodlogState extends State<Moodlog> {
  final SupabaseClient supabase = Supabase.instance.client;
  
  List<int> selectedMoodIds = []; 
  bool isSaving = false;
  bool isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTodayMoods();
  }

  // --- 1. FETCH ALL ROWS FOR TODAY ---
  Future<void> _fetchTodayMoods() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await supabase
          .from('tbl_mood_log')
          .select('mood_id')
          .eq('user_id', userId!)
          .eq('moodlog_date', today);

      if (response != null && response is List) {
        setState(() {
          selectedMoodIds = response.map((item) => item['mood_id'] as int).toList();
        });
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
    } finally {
      setState(() => isInitialLoading = false);
    }
  }

  // --- 2. FETCH MOOD TYPES ---
  Future<List<Map<String, dynamic>>> _fetchMoodTypes() async {
    return List<Map<String, dynamic>>.from(
      await supabase.from('tbl_mood').select()
    );
  }

  // --- 3. SAVE LOGIC (DELETE THEN INSERT) ---
  Future<void> _saveMoodLog() async {
    if (selectedMoodIds.isEmpty) return;

    setState(() => isSaving = true);
    try {
      final userId = supabase.auth.currentUser?.id;
      final today = DateTime.now().toIso8601String().split('T')[0];

      // Step A: Remove any moods already logged for today to avoid duplicates
      await supabase
          .from('tbl_mood_log')
          .delete()
          .eq('user_id', userId!)
          .eq('moodlog_date', today);

      // Step B: Create a list of rows to insert
      final List<Map<String, dynamic>> rowsToInsert = selectedMoodIds.map((id) {
        return {
          'user_id': userId,
          'mood_id': id,
          'moodlog_date': today,
        };
      }).toList();

      // Step C: Bulk Insert
      await supabase.from('tbl_mood_log').insert(rowsToInsert);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Moods updated successfully!")),
        );
      }
    } catch (e) {
      debugPrint("Save Error: $e");
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Moods", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      backgroundColor: const Color(0xFFFFF8F6),
      body: isInitialLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text("How are you feeling? Select all that apply."),
              ),
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetchMoodTypes(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 15,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final mood = snapshot.data![index];
                        final id = mood['mood_id'] as int;
                        final isSelected = selectedMoodIds.contains(id);

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              isSelected ? selectedMoodIds.remove(id) : selectedMoodIds.add(id);
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFFFF5D8F).withOpacity(0.2) : Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: isSelected ? const Color(0xFFFF5D8F) : Colors.grey.shade300),
                                ),
                                child: Text(mood['mood_emoji'] ?? '😐', style: const TextStyle(fontSize: 26)),
                              ),
                              const SizedBox(height: 5),
                              Text(mood['mood_name'], style: const TextStyle(fontSize: 11)),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              _buildSaveButton(),
            ],
          ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: ElevatedButton(
        onPressed: isSaving ? null : _saveMoodLog,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF5D8F),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        ),
        child: isSaving 
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text("Save Moods", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}