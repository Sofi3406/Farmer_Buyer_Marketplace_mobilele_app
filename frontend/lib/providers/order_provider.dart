import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  List<Order> get orders => _orders;

  Future<void> fetchMyOrders() async {
    final data = await ApiService.get('/orders');
    _orders = (data as List).map((o) => Order.fromJson(o)).toList();
    notifyListeners();
  }

  Future<void> placeOrder(List<Map<String, dynamic>> items, String deliveryAddress) async {
    final data = await ApiService.post('/orders', {
      'items': items,
      'deliveryAddress': deliveryAddress,
    });
    final newOrder = Order.fromJson(data);
    _orders.insert(0, newOrder);
    notifyListeners();
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await ApiService.put('/orders/$orderId/status', {'status': status});
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = Order.fromJson({..._orders[index].toJson(), 'status': status});
      notifyListeners();
    }
  }
}