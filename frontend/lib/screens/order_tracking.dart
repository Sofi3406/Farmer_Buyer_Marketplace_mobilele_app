import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  final VoidCallback? onBack;

  OrderTrackingScreen({this.onBack});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh orders on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchMyOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('My Orders'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: widget.onBack ?? () => Navigator.maybePop(context),
        ),
      ),
      body: FutureBuilder(
        future: orderProvider.fetchMyOrders(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
          if (orderProvider.orders.isEmpty) {
            return Center(child: Text('No orders yet.'));
          }
          return ListView.builder(
            itemCount: orderProvider.orders.length,
            itemBuilder: (ctx, i) {
              final order = orderProvider.orders[i];
              return Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  title: Text('Order #${order.id.substring(0,6)}'),
                  subtitle: Text('Status: ${order.status} | Total: \$${order.totalAmount}\nAddress: ${order.deliveryAddress}'),
                  trailing: Icon(Icons.track_changes),
                ),
              );
            },
          );
        },
      ),
    );
  }
}