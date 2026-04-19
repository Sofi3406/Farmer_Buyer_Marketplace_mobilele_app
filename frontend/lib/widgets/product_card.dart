import 'package:flutter/material.dart';
import '../models/product.dart';
import '../screens/product_detail.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFarmerView;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductCard({required this.product, this.isFarmerView = false, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: ListTile(
        leading: product.imageUrl.isNotEmpty ? Image.network(product.imageUrl, width: 50, height: 50, fit: BoxFit.cover) : Icon(Icons.agriculture),
        title: Text(product.name),
        subtitle: Text('\$${product.pricePerUnit} / ${product.unit}\nAvailable: ${product.quantity}'),
        trailing: isFarmerView
            ? PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit?.call();
                  }
                  if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              )
            : Icon(Icons.shopping_cart),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product))),
      ),
    );
  }
}