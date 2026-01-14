import 'package:afles_app/pages/admin/admin_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'user/user_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _redirect(); // ⬅️ Panggil _redirect, bukan _startSplash
  }

  Future<void> _redirect() async {
    // Memberikan jeda waktu untuk tampilan splash screen
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final session = supabase.auth.currentSession;

    if (session != null) {
      try {
        // Ambil data Role dari tabel profiles
        final res = await supabase
            .from('profiles')
            .select('role')
            .eq('id', session.user.id)
            .single();

        if (res['role'] == 'admin') {
          // Navigasi ke Halaman Admin
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminPage()),
          );
        } else {
          // Navigasi ke Halaman User
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const UserPage()),
          );
        }
      } catch (e) {
        // Jika gagal ambil profil, tetap ke User Page atau Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const UserPage()),
        );
      }
    } else {
      // Jika belum login, ke Beranda User
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const UserPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/logo.jpg',
          width: 120,
        ),
      ),
    );
  }
}