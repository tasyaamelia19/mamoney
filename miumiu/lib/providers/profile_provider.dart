import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final profileProvider = FutureProvider<String>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  
  if (user == null) return "Guest";

  try {
    final data = await Supabase.instance.client
        .from('profiles') 
        .select('full_name')
        .eq('id', user.id)
        .single();

    return data['full_name'] ?? "User";
  } catch (e) {
    return "User";
  }
});