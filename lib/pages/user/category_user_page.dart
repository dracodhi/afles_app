import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoryPageUser extends StatefulWidget {
  const CategoryPageUser({super.key});

  @override
  State<CategoryPageUser> createState() => _CategoryPageUserState();
}

class _CategoryPageUserState extends State<CategoryPageUser> {
  final supabase = Supabase.instance.client;
  
  List categories = [];
  List products = [];
  bool isLoading = true;
  int? selectedCategoryId; // Untuk menyimpan kategori yang sedang dipilih

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // Ambil Kategori dan Produk sekaligus saat pertama kali buka
  Future<void> fetchData() async {
    try {
      final catData = await supabase.from('categories').select().order('name');
      final prodData = await supabase.from('products').select();

      setState(() {
        categories = catData;
        products = prodData;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  // Fungsi untuk memfilter produk saat kategori diklik
  Future<void> filterProducts(int? categoryId) async {
    setState(() => isLoading = true);
    try {
      var query = supabase.from('products').select();
      
      // Jika categoryId tidak null, tambahkan filter
      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      final data = await query;
      setState(() {
        products = data;
        selectedCategoryId = categoryId;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error Filter: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kategori Produk", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // --- HORIZONTAL CATEGORY LIST ---
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length + 1, // +1 untuk pilihan "Semua"
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Tombol "Semua Produk"
                  return CategoryChip(
                    label: "Semua",
                    isSelected: selectedCategoryId == null,
                    onTap: () => filterProducts(null),
                  );
                }
                
                final cat = categories[index - 1];
                return CategoryChip(
                  label: cat['name'],
                  isSelected: selectedCategoryId == cat['id'],
                  onTap: () => filterProducts(cat['id']),
                );
              },
            ),
          ),

          // --- PRODUCT GRID ---
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : products.isEmpty
                    ? const Center(child: Text("Tidak ada produk di kategori ini."))
                    : GridView.builder(
                        padding: const EdgeInsets.all(15),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(product: product);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// Widget untuk Chip Kategori
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({super.key, required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.grey[200],
          borderRadius: BorderRadius.circular(25),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// Widget untuk Kartu Produk
class ProductCard extends StatelessWidget {
  final Map product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Image.network(
                product['image'] ?? 'https://via.placeholder.com/150',
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  "Rp ${product['price']}",
                  style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}