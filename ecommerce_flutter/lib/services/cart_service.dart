import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class CartService {
  // HAPUS 's' pada carts agar sesuai dengan rute app.post('/cart/add') di Node.js
  final String baseUrl = "http://localhost:8000/cart";

  Map<String, String> get _headers => {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  Future<List<dynamic>> getCart() async {
    try {
      // Mengambil data untuk user_id "1" sesuai rute app.get('/cart/:user_id')
      final response = await http.get(
        Uri.parse('$baseUrl/1'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Backend Node.js Anda membungkus data dalam field 'items'
        return data['items'] ?? [];
      }
      return [];
    } catch (e) {
      log("Error getCart: $e");
      return [];
    }
  }

  Future<bool> addToCart(Product product, int quantity) async {
    try {
      final Map<String, dynamic> body = {
        "user_id": "1", // WAJIB ada agar tidak error di Backend
        "product_id": product.id.toString(), // Pastikan String agar konsisten
        "product_name": product.name,
        "price": product.price.toDouble(),
        "quantity": quantity
      };

      final response = await http.post(
        Uri.parse('$baseUrl/add'),
        headers: _headers,
        body: jsonEncode(body),
      );

      return response.statusCode == 200;
    } catch (e) {
      log("Connection Error: $e");
      return false;
    }
  }

  Future<bool> removeFromCart(String productId) async {
    try {
      // Sesuai rute app.delete('/cart/:user_id/:product_id')
      final response = await http.delete(
        Uri.parse('$baseUrl/1/$productId'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      log("Error removeFromCart: $e");
      return false;
    }
  }
}