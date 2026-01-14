import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  final Map product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product['name'])),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(product['image'], width: double.infinity, height: 300, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['name'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Rp ${product['price']}", style: const TextStyle(fontSize: 20, color: Colors.blue)),
                  const SizedBox(height: 16),
                  const Text("Deskripsi", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(product['description'] ?? 'Tidak ada deskripsi'),
                ],
              ),
            )
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () { /* Logika Tambah ke Keranjang */ },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
          child: const Text("TAMBAH KE KERANJANG"),
        ),
      ),
    );
  }
}