import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user/Feedback.dart';
import 'package:user/app.dart';


Future<void> main() async {
  await Supabase.initialize(
    url: 'https://fzczhfzjrzbswjelfcdh.supabase.co',
    anonKey: 'sb_publishable_fAL4OjLBtK_o-iShC1coiA_wY-zJCxY',
  );
  runApp(MainApp());
}
final supabase = Supabase.instance.client;

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      home: App(),
      );
  }
}
