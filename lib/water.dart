import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class Water extends StatefulWidget {
  const Water({super.key});

  @override
  State<Water> createState() => _WaterState();
}

class _WaterState extends State<Water> {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Settings Variables
  int _dailyGoalMl = 2500;
  int _customCupMl = 250;
  bool _isMetric = true; // true = ml, false = fl oz

  int _currentIntakeMl = 0;
  List<Map<String, dynamic>> _weeklyData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // --- Logic Helpers ---
  String get _todayDate => DateTime.now().toIso8601String().split('T')[0];
  double _mlToOz(int ml) => ml / 29.5735;
  int _ozToMl(double oz) => (oz * 29.5735).round();

  String _formatValue(int ml) {
    if (_isMetric) return "$ml ml";
    return "${_mlToOz(ml).toStringAsFixed(1)} fl oz";
  }

  // --- Database Operations ---
  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await _fetchTodayIntake();
    await _fetchWeeklyAnalytics();
    setState(() => _isLoading = false);
  }

  Future<void> _fetchTodayIntake() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;
      final response = await _supabase.from('tbl_water').select('amount_ml').eq('user_id', userId).eq('entry_date', _todayDate);
      _currentIntakeMl = (response as List).fold(0, (sum, item) => sum + (item['amount_ml'] as int));
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> _fetchWeeklyAnalytics() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      final weekAgo = DateTime.now().subtract(const Duration(days: 6)).toIso8601String().split('T')[0];
      final response = await _supabase.from('tbl_water').select('amount_ml, entry_date').eq('user_id', userId!).gte('entry_date', weekAgo);

      Map<String, int> grouped = {};
      for (var row in response) {
        String date = row['entry_date'];
        grouped[date] = (grouped[date] ?? 0) + (row['amount_ml'] as int);
      }

      _weeklyData = List.generate(7, (i) {
        DateTime d = DateTime.now().subtract(Duration(days: 6 - i));
        String key = d.toIso8601String().split('T')[0];
        return {'day': DateFormat('E').format(d), 'amount': grouped[key] ?? 0};
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> _addWater(int ml) async {
    final userId = _supabase.auth.currentUser?.id;
    await _supabase.from('tbl_water').insert({'user_id': userId, 'amount_ml': ml, 'entry_date': _todayDate});
    _refreshData();
  }

  // --- New Functionality: Undo ---
  Future<void> _decreaseWater() async {
    final userId = _supabase.auth.currentUser?.id;
    try {
      final response = await _supabase
          .from('tbl_water')
          .select()
          .eq('user_id', userId!)
          .eq('entry_date', _todayDate)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null) {
        await _supabase.from('tbl_water').delete().eq('water_id', response['water_id']);
        _refreshData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Last entry removed"), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      debugPrint("Error decreasing water: $e");
    }
  }

  // --- Dialogs ---
  void _showSettingDialog(String title, int currentVal, Function(int) onSave) {
    final controller = TextEditingController(text: currentVal.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Set $title (${_isMetric ? 'ml' : 'fl oz'})"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Enter value"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              int val = int.tryParse(controller.text) ?? currentVal;
              onSave(_isMetric ? val : _ozToMl(val.toDouble()));
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = (_currentIntakeMl / _dailyGoalMl).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Hydration Pro", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  _buildProgressCircle(progress),
                  const SizedBox(height: 10),
                  Text("Goal: ${_formatValue(_dailyGoalMl)}", style: TextStyle(color: Colors.blueGrey.shade300, fontSize: 16)),
                  
                  const SizedBox(height: 35),
                  // Quick Add Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _actionBtn(_customCupMl, Icons.local_drink, "Custom Cup"),
                      _actionBtn(500, Icons.water_drop, "Large Bottle"),
                    ],
                  ),
                  
                  // --- RESTORED UNDO OPTION ---
                  const SizedBox(height: 15),
                  TextButton.icon(
                    onPressed: _currentIntakeMl > 0 ? _decreaseWater : null,
                    icon: const Icon(Icons.undo, size: 18),
                    label: const Text("Undo Last Entry"),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      disabledForegroundColor: Colors.grey.shade400,
                    ),
                  ),

                  const Divider(height: 30),
                  _buildAnalytics(),
                  
                  const SizedBox(height: 24),
                  _buildSettingsCard(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressCircle(double progress) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 190, height: 190,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 12,
            backgroundColor: Colors.blue.shade50,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
          ),
        ),
        Column(
          children: [
            Text(_formatValue(_currentIntakeMl).split(' ')[0], style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold)),
            Text(_isMetric ? "ml" : "fl oz", style: const TextStyle(color: Colors.grey, fontSize: 18)),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalytics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 12),
          child: Text("Weekly Analytics", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Container(
          height: 160,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: _weeklyData.map((data) {
              double barHeight = (data['amount'] / _dailyGoalMl * 100).clamp(8.0, 100.0);
              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Tooltip(message: _formatValue(data['amount']), child: Container(width: 14, height: barHeight, decoration: BoxDecoration(color: Colors.blue.shade300, borderRadius: BorderRadius.circular(6)))),
                  const SizedBox(height: 8),
                  Text(data['day'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: Colors.grey.shade100)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tune, size: 20, color: Colors.blue),
                SizedBox(width: 8),
                Text("Personalization", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: Colors.blue.withOpacity(0.1), child: const Icon(Icons.straighten, color: Colors.blue, size: 20)),
              title: const Text("Unit"),
              subtitle: Text(_isMetric ? "Metric" : "Imperial"),
              trailing: Switch(
                value: _isMetric,
                onChanged: (val) => setState(() => _isMetric = val),
              ),
            ),
            _settingsTile(Icons.flag_outlined, "Daily Goal", _formatValue(_dailyGoalMl), () {
              _showSettingDialog("Daily Goal", _isMetric ? _dailyGoalMl : _mlToOz(_dailyGoalMl).round(), (v) => setState(() => _dailyGoalMl = v));
            }),
            _settingsTile(Icons.local_drink_outlined, "Cup Size", _formatValue(_customCupMl), () {
              _showSettingDialog("Cup Size", _isMetric ? _customCupMl : _mlToOz(_customCupMl).round(), (v) => setState(() => _customCupMl = v));
            }),
          ],
        ),
      ),
    );
  }

  Widget _settingsTile(IconData icon, String title, String value, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(backgroundColor: Colors.blue.withOpacity(0.1), child: Icon(icon, color: Colors.blue, size: 20)),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _actionBtn(int ml, IconData icon, String label) {
    return InkWell(
      onTap: () => _addWater(ml),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 130,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
        child: Column(
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            const SizedBox(height: 8),
            Text(_formatValue(ml), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}