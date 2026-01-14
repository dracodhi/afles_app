import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Pesanan Saya"), centerTitle: true),
      body: FutureBuilder(
        // Sesuaikan dengan nama tabel pesanan Anda, misal 'orders'
        future: supabase.from('orders').select().eq('user_id', user?.id ?? '').order('created_at'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
            return const Center(child: Text("Belum ada pesanan"));
          }

          final orders = snapshot.data as List;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text("Order ID: ${order['id']}"),
                subtitle: Text("Total: Rp ${order['total_price']}"),
                trailing: Text(order['status'] ?? 'Pending'),
              );
            },
          );
        },
      ),
    );
  }
}