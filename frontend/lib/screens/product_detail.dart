import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  ProductDetailScreen({required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.imageUrl.isNotEmpty) Image.network(product.imageUrl, height: 200),
            Text(product.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Price: \$${product.pricePerUnit} / ${product.unit}'),
            Text('Available: ${product.quantity} ${product.unit}'),
            Text('Farmer: ${product.farmerName}'),
            Text('Location: ${product.location['address'] ?? ''}'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                cart.addItem(product.id, product.name, product.pricePerUnit);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to cart')));
              },
              child: Text('Add to Cart'),
            ),
          ],
        ),
      ),
    );
  }
}