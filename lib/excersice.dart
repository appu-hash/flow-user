import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class Excersice extends StatefulWidget {
  const Excersice({super.key});

  @override
  State<Excersice> createState() => _ExcersiceState();
}

class _ExcersiceState extends State<Excersice> {
  final SupabaseClient supabase = Supabase.instance.client;

  // --- Helpers ---

  /// Decodes Base64 string to Uint8List for Image.memory
  Uint8List _bytesFromBase64(String base64String) {
    try {
      // Remove the 'data:image/jpeg;base64,' prefix if present
      String cleanString = base64String.contains(',') 
          ? base64String.split(',')[1] 
          : base64String;
      return base64Decode(cleanString.trim());
    } catch (e) {
      debugPrint("Error decoding base64: $e");
      return Uint8List(0); // Return empty list on error
    }
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not launch link")),
        );
      }
    }
  }

  // --- UI Components ---

  Widget _buildPlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      appBar: AppBar(
        title: const Text("Recommended Exercises", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('tbl_excercise').stream(primaryKey: ['exercise_id']),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
          }

          final exercises = snapshot.data!;

          if (exercises.isEmpty) {
            return const Center(
              child: Text("No exercises added yet.", 
                style: TextStyle(color: Colors.grey, fontSize: 16)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final item = exercises[index];
              final String? photoData = item['photo_url'];
              
              return Card(
                margin: const EdgeInsets.only(bottom: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 4,
                shadowColor: Colors.black12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Exercise Image (Base64 or Network)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: _buildImageWidget(photoData),
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item['title'] ?? 'Exercise Name',
                                  style: const TextStyle(
                                    fontSize: 20, 
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B2559),
                                  ),
                                ),
                              ),
                              if (item['video_link'] != null && item['video_link'].toString().isNotEmpty)
                                IconButton(
                                  onPressed: () => _launchURL(item['video_link']),
                                  icon: const Icon(Icons.play_circle_fill, color: Colors.blueAccent, size: 30),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item['description'] ?? 'No description available.',
                            style: TextStyle(
                              fontSize: 14, 
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Logic to determine which Image provider to use
  Widget _buildImageWidget(String? photoData) {
    if (photoData == null || photoData.isEmpty) {
      return _buildPlaceholder();
    }

    // Check if the string is a Base64 data URI
    if (photoData.startsWith('data:image') || !photoData.startsWith('http')) {
      final bytes = _bytesFromBase64(photoData);
      if (bytes.isEmpty) return _buildPlaceholder();
      
      return Image.memory(
        bytes,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    } else {
      // Otherwise treat as a standard URL
      return Image.network(
        photoData,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }
  }
}