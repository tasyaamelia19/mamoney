import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';  
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(  
    url: 'https://dstfktjfijgubkdlzlrw.supabase.co',  
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRzdGZrdGpmaWpndWJrZGx6bHJ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg2MzE5OTUsImV4cCI6MjA4NDIwNzk5NX0.ys5JpxmIR1LbNgraWLEa3nLOf5y74li5p6Ajz0x0bJI',  
  );
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'MaMoney',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: authState.when(
        data: (user) {
          print('Auth data received: $user');  // Debug: Cetak user
          return user != null ? HomeScreen() : LoginScreen();
        },
        loading: () {
          print('Auth still loading...');  // Debug: Cetak loading
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),  // Oval loading
          );
        },
        error: (err, stack) {
          print('Auth error: $err, stack: $stack');  // Debug: Cetak error
          return Scaffold(
            body: Center(child: Text('Error: $err')),  // Tampilkan error
          );
        },
      ),
    );
  }
}