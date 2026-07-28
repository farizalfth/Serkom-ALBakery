import 'package:flutter/material.dart';

class PesananService extends ChangeNotifier {
  static final PesananService _instance = PesananService._internal();
  factory PesananService() => _instance;
  PesananService._internal();

  final List<Map<String, dynamic>> _orderHistory = [];
  List<Map<String, dynamic>> get history => _orderHistory;

  // Pastikan tipe data subtotal dan ongkir adalah int
  void tambahPesanan({
    required String orderId, 
    required List<Map<String, dynamic>> items, 
    required int subtotal, 
    required int ongkir,
    required String namaPembeli, // Kita tambahkan String untuk Nama
  }) {
    _orderHistory.insert(0, {
      'id': orderId,
      'items': List.from(items),
      'tanggal': DateTime.now(),
      'subtotal': subtotal,
      'ongkir': ongkir,
      'total': subtotal + ongkir,
      'nama': namaPembeli,
    });
    notifyListeners();
  }
}