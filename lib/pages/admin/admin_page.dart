import 'package:afles_app/pages/admin/add_category_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ⬅️ Tambahkan ini
import '../user/user_page.dart';
import 'add_product_page.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final supabase = Supabase.instance.client; // ⬅️ Inisialisasi client
  List products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    checkRole(); // ⬅️ Sekarang mengecek ke database Supabase
    fetchProducts();
  }

  // 1. Perbaikan Cek Role ke Supabase
  void checkRole() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      _redirectToUserPage();
      return;
    }

    try {
      final data = await supabase
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .single();

      if (data['role'] != 'admin') {
        _redirectToUserPage();
      }
    } catch (e) {
      debugPrint("Error check role: $e");
      _redirectToUserPage();
    }
  }

  void _redirectToUserPage() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const UserPage()),
      );
    }
  }

  // 2. Perbaikan Ambil Produk dari Supabase
  Future<void> fetchProducts() async {
    try {
      final data = await supabase
          .from('products')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        products = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetch products: $e");
      setState(() => isLoading = false);
    }
  }

  // 3. Fungsi Hapus Produk
  Future<void> deleteProduct(int id) async {
    try {
      await supabase.from('products').delete().eq('id', id);
      fetchProducts(); // Refresh list setelah hapus
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produk berhasil dihapus")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menghapus: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Page'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const UserPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddProductPage(),
                          ),
                        );

                        if (result == true) {
                          fetchProducts();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("Tambah Produk Baru"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddCategoryPage(),
                          ),
                        );

                        if (result == true) {
                          fetchProducts();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text("Tambah Category Baru"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];

                      return ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: NetworkImage(product['image'] ?? 'https://via.placeholder.com/150'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        title: Text(product['name']),
                        subtitle: Text("Rp ${product['price']}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteProduct(product['id']),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}