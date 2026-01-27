import 'package:flutter/material.dart';
import 'package:mamoney/screens/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://dstfktjfijgubkdlzlrw.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRzdGZrdGpmaWpndWJrZGx6bHJ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg2MzE5OTUsImV4cCI6MjA4NDIwNzk5NX0.ys5JpxmIR1LbNgraWLEa3nLOf5y74li5p6Ajz0x0bJI',
  );

  runApp(const ProviderScope(child: MaMoneyApp()));
}

class MaMoneyApp extends StatelessWidget {
  const MaMoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: LoginScreen(),
 );
  }
}