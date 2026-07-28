import 'package:flutter/material.dart';

class CartService extends ChangeNotifier {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final List<Map<String, dynamic>> _cartItems = [];
  List<Map<String, dynamic>> get items => _cartItems;

  void addToCart(Map<String, dynamic> product) {
    int index = _cartItems.indexWhere((item) => item['id'] == product['id']);
    if (index != -1) {
      _cartItems[index]['qty']++;
    } else {
      _cartItems.add({
        'id': product['id'],
        'name': product['name'],
        'price': product['price'],
        'image_url': product['image_url'],
        'qty': 1,
      });
    }
    notifyListeners();
  }

  // Tambahkan fungsi ini agar UI tidak error saat panggil notifyListeners
  void updateQuantity(int index, int newQty) {
    if (newQty > 0) {
      _cartItems[index]['qty'] = newQty;
      notifyListeners();
    }
  }

  void removeItem(int index) {
    _cartItems.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners(); // INI WAJIB ADA agar UI langsung update ke 0
  }
}
