import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ⬅️ IMPORT INI
import 'pages/splash_page.dart';

void main() async {
  // 1. Pastikan widget terikat
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inisialisasi Supabase
  await Supabase.initialize(
    url: 'https://smlsxlouvjqttdhurfmy.supabase.co', // Ganti dengan URL Anda
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNtbHN4bG91dmpxdHRkaHVyZm15Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgzNjIwMTcsImV4cCI6MjA4MzkzODAxN30.mfFALciJl_gHOv0xxRe_YdENAVlHc4Esk9CRYP2H3Mw',              // Ganti dengan Anon Key Anda
  );

  runApp(const MyApp());
}

// Helper untuk akses Supabase lebih mudah di mana saja
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Afles App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashPage(), 
    );
  }
}