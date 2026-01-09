import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();
  List<CartItem> _items = [];
  bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => _items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      final rawData = await _cartService.getCart();
      // Pastikan model CartItem.fromJson Anda cocok dengan key dari Node.js
      // (product_id, product_name, price, quantity)
      _items = rawData.map((json) => CartItem.fromJson(json)).toList();
    } catch (e) {
      _items = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addItem(Product product) async {
    // Mengirim quantity 1 untuk menambah
    bool success = await _cartService.addToCart(product, 1);
    if (success) await loadCart();
    return success;
  }

  Future<bool> decreaseItem(Product product) async {
    // Mengirim quantity -1 untuk mengurangi di backend
    bool success = await _cartService.addToCart(product, -1);
    if (success) await loadCart();
    return success;
  }

  Future<void> deleteItem(dynamic productId) async {
    // Pastikan memanggil removeFromCart yang ada di CartService
    // Kita kirim .toString() agar cocok dengan rute URL di backend
    if (await _cartService.removeFromCart(productId.toString())) {
      await loadCart();
    }
  }
}