import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_category_page.dart'; // Import file kategori yang dibuat sebelumnya

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final supabase = Supabase.instance.client;
  
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  
  File? _imageFile;
  bool isLoading = false;

  // Variabel untuk Kategori
  List<Map<String, dynamic>> _categories = [];
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _fetchCategories(); // Ambil daftar kategori saat halaman dibuka
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await supabase.from('categories').select().order('name');
      setState(() {
        _categories = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) setState(() => _imageFile = File(pickedFile.path));
  }

  void submit() async {
    if (_imageFile == null || nameController.text.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gambar, Nama, dan Kategori wajib diisi")));
      return;
    }

    setState(() => isLoading = true);

    try {
      // 1. Upload ke Storage
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
      final path = 'public/$fileName';
      await supabase.storage.from('product-images').upload(path, _imageFile!);
      final String imageUrl = supabase.storage.from('product-images').getPublicUrl(path);

      // 2. Simpan ke Database (Gunakan category_id, bukan category)
      await supabase.from('products').insert({
        'name': nameController.text.trim(),
        'description': descController.text.trim(),
        'price': int.tryParse(priceController.text) ?? 0,
        'stock': int.tryParse(stockController.text) ?? 0,
        'category_id': _selectedCategoryId, // Kirim ID integer
        'image': imageUrl,
      });

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Produk")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Preview Gambar
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180, width: double.infinity,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                child: _imageFile != null 
                  ? Image.file(_imageFile!, fit: BoxFit.cover) 
                  : const Icon(Icons.add_a_photo, size: 50),
              ),
            ),
            const SizedBox(height: 16),
            
            // Input Teks
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Produk")),
            const SizedBox(height: 12),
            
            // DROPDOWN KATEGORI

            TextField(controller: priceController, decoration: const InputDecoration(labelText: "Harga"), keyboardType: TextInputType.number),
            TextField(controller: stockController, decoration: const InputDecoration(labelText: "Stok"), keyboardType: TextInputType.number),
            const SizedBox(height: 24),
            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              hint: const Text("Pilih Kategori"),
              items: _categories.map((cat) {
                return DropdownMenuItem<int>(value: cat['id'], child: Text(cat['name']));
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            
            // Tombol tambah kategori jika tidak ada di list
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategoryPage()));
                  if (res == true) _fetchCategories();
                },
                child: const Text("+ Tambah Kategori Baru"),
              ),
            ),
            
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : submit,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                child: isLoading ? const CircularProgressIndicator() : const Text("SIMPAN PRODUK"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}