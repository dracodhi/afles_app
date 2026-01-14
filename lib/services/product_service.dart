import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  static const String baseUrl = "http://localhost/afles_app/api";

  static Future<List> getProducts() async {
    final res = await http.get(Uri.parse("$baseUrl/product.php"));
    final json = jsonDecode(res.body);
    return json['data'] ?? [];
  }

  static Future<bool> addProduct(
    String name,
    String price,
    String image,
  ) async {
    final res = await http.post(
      Uri.parse("$baseUrl/add_product.php"),
      body: {'name': name, 'price': price, 'image': image},
    );

    final json = jsonDecode(res.body);
    return json['success'] == true;
  }
}
