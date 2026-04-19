import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> get products => _products;
  bool _loading = false;
  bool get loading => _loading;

  Future<void> fetchProducts({String? lat, String? lng, String? category, double? minPrice, double? maxPrice}) async {
    _loading = true;
    notifyListeners();
    try {
      String url = '/products?';
      if (lat != null && lng != null) url += 'lat=$lat&lng=$lng&';
      if (category != null) url += 'category=$category&';
      if (minPrice != null) url += 'minPrice=$minPrice&';
      if (maxPrice != null) url += 'maxPrice=$maxPrice&';
      final data = await ApiService.get(url);
      _products = (data as List).map((p) => Product.fromJson(p)).toList();
    } catch (e) {
      print(e);
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> addProduct(Map<String, dynamic> productData) async {
    await ApiService.post('/products', productData);
    await fetchProducts();
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> productData) async {
    await ApiService.put('/products/$productId', productData);
    await fetchProducts();
  }

  Future<void> deleteProduct(String productId) async {
    await ApiService.delete('/products/$productId');
    await fetchProducts();
  }
}