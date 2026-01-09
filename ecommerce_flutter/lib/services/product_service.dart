// ... import yang sudah ada
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  final String baseUrl = "http://172.19.96.1:3000/products";

  // GET (Sudah ada)
  Future<List<Product>> getProducts() async {
    // ... codingan getProducts kamu yang tadi ...
    // (Pastikan return-nya sudah benar sesuai json['data'])
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      final List<dynamic> productsData = responseData['data'];
      return productsData.map((json) => Product.fromJson(json)).toList();
    } else {
      return [];
    }
  }

  // POST: Tambah Produk Baru
  Future<bool> addProduct(Product product) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": product.name,
          "price": product.price,
          "description": product.description,
          "image": product.image,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error adding product: $e");
      return false;
    }
  }

  // PUT: Update Produk
  Future<bool> updateProduct(int id, Product product) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": product.name,
          "price": product.price,
          "description": product.description,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error updating product: $e");
      return false;
    }
  }

  // DELETE: Hapus Produk
  Future<bool> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));
      return response.statusCode == 200;
    } catch (e) {
      print("Error deleting product: $e");
      return false;
    }
  }
}