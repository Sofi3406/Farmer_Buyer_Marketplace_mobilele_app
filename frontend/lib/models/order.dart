class OrderItem {
  final String productId, productName;
  final int quantity;
  final double priceAtOrder;
  OrderItem({required this.productId, required this.productName, required this.quantity, required this.priceAtOrder});

  Map<String, dynamic> toJson() {
    return {
      'product': {
        '_id': productId,
        'name': productName,
      },
      'quantity': quantity,
      'priceAtOrder': priceAtOrder,
    };
  }
}

class Order {
  final String id, buyerId, farmerId, status, deliveryAddress;
  final List<OrderItem> items;
  final double totalAmount;
  final DateTime createdAt;
  Order({
    required this.id,
    required this.buyerId,
    required this.farmerId,
    required this.status,
    required this.deliveryAddress,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
  });
  factory Order.fromJson(Map<String, dynamic> json) {
    final products = json['products'] as List;
    return Order(
      id: json['_id'],
      buyerId: json['buyer']['_id'],
      farmerId: json['farmer']['_id'],
      status: json['status'],
      deliveryAddress: json['deliveryAddress'],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      items: products.map((p) => OrderItem(
        productId: p['product']['_id'],
        productName: p['product']['name'],
        quantity: p['quantity'],
        priceAtOrder: (p['priceAtOrder'] as num).toDouble(),
      )).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'buyer': {'_id': buyerId},
      'farmer': {'_id': farmerId},
      'status': status,
      'deliveryAddress': deliveryAddress,
      'totalAmount': totalAmount,
      'createdAt': createdAt.toIso8601String(),
      'products': items.map((item) => item.toJson()).toList(),
    };
  }
}