import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_globals.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import 'order_tracking.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback? onBack;

  CartScreen({this.onBack});

  final TextEditingController addressCtrl = TextEditingController();

  void _showMessage(BuildContext context, String message, {Color? backgroundColor}) {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: onBack ?? () => Navigator.maybePop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: cart.items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_cart_outlined, size: 72, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          SizedBox(height: 8),
                          Text('Go back to the marketplace and add products to your cart.', textAlign: TextAlign.center),
                          SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: onBack ?? () => Navigator.maybePop(context),
                            child: Text('Back to Market'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (ctx, i) {
                      final item = cart.items[i];
                      return ListTile(
                        title: Text(item.name),
                        subtitle: Text('\$${item.price} x ${item.quantity}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: Icon(Icons.remove), onPressed: () => cart.updateQuantity(item.productId, item.quantity - 1)),
                            Text('${item.quantity}'),
                            IconButton(icon: Icon(Icons.add), onPressed: () => cart.updateQuantity(item.productId, item.quantity + 1)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(controller: addressCtrl, decoration: InputDecoration(labelText: 'Delivery Address')),
                SizedBox(height: 8),
                Text('Total: \$${cart.totalPrice}', style: TextStyle(fontSize: 18)),
                SizedBox(height: 12),
                ElevatedButton(
                  onPressed: cart.items.isEmpty
                      ? null
                      : () async {
                          try {
                            final items = cart.items.map((i) => {'productId': i.productId, 'quantity': i.quantity}).toList();
                            await orderProvider.placeOrder(items, addressCtrl.text.trim());
                            cart.clearCart();
                            _showMessage(context, 'Order placed successfully.');
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen()));
                          } catch (e) {
                            final message = e.toString().replaceFirst('Exception: ', '');
                            _showMessage(context, message, backgroundColor: Colors.red);
                          }
                        },
                  child: Text('Place Order'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}