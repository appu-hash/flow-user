import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:user/main.dart'; 

class Calender extends StatefulWidget {
  const Calender({super.key});

  @override
  State<Calender> createState() => _CalenderState();
}

class _CalenderState extends State<Calender> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  List<Map<String, dynamic>> _allCycles = [];
  List<Map<String, dynamic>> _selectedDayMoods = [];
  List<Map<String, dynamic>> _selectedDaySymptoms = [];
  
  bool _isLoading = true;
  bool _isLogsLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _initializeData();
  }

  // Ensure cycle data and today's logs are fetched in order
  Future<void> _initializeData() async {
    await _fetchCycleData();
    if (_selectedDay != null) {
      await _fetchLogsForDay(_selectedDay!);
    }
  }

  // --- DATABASE: FETCH GLOBAL CYCLE DATA ---
  Future<void> _fetchCycleData() async {
    try {
      final data = await supabase.from('tbl_cycle').select();
      if (mounted) {
        setState(() {
          _allCycles = List<Map<String, dynamic>>.from(data);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching cycles: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- DATABASE: FETCH MOODS & SYMPTOMS FOR A SPECIFIC DAY ---
  Future<void> _fetchLogsForDay(DateTime date) async {
    if (!mounted) return;
    setState(() => _isLogsLoading = true);
    
    try {
      // Use YYYY-MM-DD format to match database storage
      final String dateString = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final userId = supabase.auth.currentUser?.id;

      if (userId == null) return;

      // Fetch Moods with Join
      final moodData = await supabase
          .from('tbl_mood_log')
          .select('tbl_mood(mood_name, mood_emoji)')
          .eq('user_id', userId)
          .eq('moodlog_date', dateString);

      // Fetch Symptoms with Join
      final symptomData = await supabase
          .from('tbl_symptom_log')
          .select('tbl_symptom(symptom_name, symptom_emoji)')
          .eq('user_id', userId)
          .eq('symptomlog_date', dateString);

      if (mounted) {
        setState(() {
          _selectedDayMoods = List<Map<String, dynamic>>.from(moodData);
          _selectedDaySymptoms = List<Map<String, dynamic>>.from(symptomData);
          _isLogsLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching logs: $e");
      if (mounted) {
        setState(() {
          _selectedDayMoods = [];
          _selectedDaySymptoms = [];
          _isLogsLoading = false;
        });
      }
    }
  }

  // --- LOGIC HELPERS ---
  bool _isPeriodDay(DateTime day) {
    for (var cycle in _allCycles) {
      DateTime start = DateTime.parse(cycle['start_date']);
      DateTime end = DateTime.parse(cycle['end_date']);
      if (_isDayInRange(day, start, end)) return true;
    }
    return false;
  }

  bool _isFertileDay(DateTime day) {
    for (var cycle in _allCycles) {
      DateTime start = DateTime.parse(cycle['start_date']);
      int cycleLength = int.tryParse(cycle['cycle_length'].toString()) ?? 28;
      DateTime nextPeriodStart = start.add(Duration(days: cycleLength));
      DateTime ovulationDay = nextPeriodStart.subtract(const Duration(days: 14));
      DateTime fertileStart = ovulationDay.subtract(const Duration(days: 4));
      DateTime fertileEnd = ovulationDay.add(const Duration(days: 1));
      if (_isDayInRange(day, fertileStart, fertileEnd)) return true;
    }
    return false;
  }
  bool _isOvulationDay(DateTime day) {
    for (var cycle in _allCycles) {
      DateTime start = DateTime.parse(cycle['start_date']);
      int cycleLength = int.tryParse(cycle['cycle_length'].toString()) ?? 28;
      DateTime nextPeriodStart = start.add(Duration(days: cycleLength));
      DateTime ovulationDay = nextPeriodStart.subtract(const Duration(days: 14));
      if (isSameDay(day, ovulationDay)) return true;
    }
    return false;
  }

  bool _isDayInRange(DateTime day, DateTime start, DateTime end) {
    DateTime d = DateTime(day.year, day.month, day.day);
    DateTime s = DateTime(start.year, start.month, start.day);
    DateTime e = DateTime(end.year, end.month, end.day);
    return (d.isAtSameMomentAs(s) || d.isAfter(s)) && (d.isAtSameMomentAs(e) || d.isBefore(e));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Cycle Tracker", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.pinkAccent))
          : SingleChildScrollView(
              child: Column(
                children: [
                  TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    startingDayOfWeek: StartingDayOfWeek.sunday,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                      _fetchLogsForDay(selectedDay);
                    },
                    calendarBuilders: CalendarBuilders(
                      prioritizedBuilder: (context, day, focusedDay) {
                        if (_isPeriodDay(day)) {
                          return _buildDayCell(day, const Color(0xFFFFEBF2), Colors.pinkAccent, null);
                        }
                        if (_isFertileDay(day)) {
                          bool isOvulation = _isOvulationDay(day);
                          return _buildDayCell(
                              day,
                              const Color(0xFFFFF9C4),
                              Colors.black,
                              isOvulation ? Icons.circle : Icons.eco,
                              iconColor: isOvulation ? Colors.orange : Colors.green);
                        }
                        return null;
                      },
                    ),
                    headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
                  ),
                  const SizedBox(height: 10),
                  _buildLegend(),
                  const Divider(height: 40, thickness: 1, indent: 20, endIndent: 20),
                  _buildDailyLogSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildDayCell(DateTime day, Color bgColor, Color textColor, IconData? icon, {Color iconColor = Colors.green}) {
    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Stack(
        children: [
          if (icon != null) Positioned(top: 2, right: 2, child: Icon(icon, size: 10, color: iconColor)),
          Center(child: Text('${day.day}', style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _legendItem(Colors.pinkAccent, "Period"),
          _legendItem(Colors.green, "Fertile"),
          _legendItem(Colors.orange, "Ovulation"),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildDailyLogSection() {
    if (_selectedDay == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Activity: ${_selectedDay!.day} ${_getMonthName(_selectedDay!.month)}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.edit_note, color: Colors.pinkAccent),
            ],
          ),
          const SizedBox(height: 15),
          if (_isLogsLoading)
            const Center(child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(strokeWidth: 2),
            ))
          else if (_selectedDayMoods.isEmpty && _selectedDaySymptoms.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text("No moods or symptoms logged for this day.", style: TextStyle(color: Colors.grey)),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedDayMoods.isNotEmpty) ...[
                  const Text("Moods", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedDayMoods.map((m) => _buildLogChip(m['tbl_mood'])).toList(),
                  ),
                  const SizedBox(height: 15),
                ],
                if (_selectedDaySymptoms.isNotEmpty) ...[
                  const Text("Symptoms", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _selectedDaySymptoms.map((s) => _buildLogChip(s['tbl_symptom'])).toList(),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildLogChip(dynamic data) {
    if (data == null) return const SizedBox();
    String name = data['mood_name'] ?? data['symptom_name'] ?? "Unknown";
    String emoji = data['mood_emoji'] ?? data['symptom_emoji'] ?? "😐";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.pink.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji),
          const SizedBox(width: 4),
          Text(name, style: const TextStyle(fontSize: 12, color: Colors.pink)),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const names = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return names[month];
  }
}