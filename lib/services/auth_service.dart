import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final client = Supabase.instance.client;

  // Cek apakah ada user yang sedang login
  static User? get currentUser => client.auth.currentUser;

  // Cek apakah user adalah admin (berdasarkan tabel profiles yang kita buat)
  static Future<bool> isAdmin() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return false;

    final data = await client
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .single();
    
    return data['role'] == 'admin';
  }
}