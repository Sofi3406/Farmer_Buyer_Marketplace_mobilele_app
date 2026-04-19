import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../app_globals.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import 'order_tracking.dart';
import 'profile_screen.dart';

class FarmerDashboard extends StatefulWidget {
  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  String? _updatingProductId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
    });
  }

  void _showMessage(String message, {Color? backgroundColor}) {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  void _jumpToTab(int index) {
    final controller = DefaultTabController.of(context);
    controller.animateTo(index);
  }

  Map<String, dynamic> _payloadFromProduct(Product product, {double? pricePerUnit, int? quantity}) {
    final images = product.images.isNotEmpty
        ? product.images
        : (product.imageUrl.isNotEmpty ? [product.imageUrl] : <String>[]);

    return {
      'name': product.name,
      'pricePerUnit': pricePerUnit ?? product.pricePerUnit,
      'quantity': quantity ?? product.quantity,
      'unit': product.unit,
      'category': product.category,
      'location': {
        'coordinates': product.location['coordinates'] ?? [0, 0],
        'address': product.location['address'] ?? '',
      },
      'images': images,
    };
  }

  Future<void> _updateQuantityInline(Product product, int nextQuantity) async {
    if (_updatingProductId != null) return;
    if (nextQuantity < 1) {
      _showMessage('Quantity cannot be less than 1.', backgroundColor: Colors.red);
      return;
    }

    setState(() => _updatingProductId = product.id);
    try {
      await context.read<ProductProvider>().updateProduct(
            product.id,
            _payloadFromProduct(product, quantity: nextQuantity),
          );
      _showMessage('Quantity updated.');
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _showMessage(message, backgroundColor: Colors.red);
    } finally {
      if (mounted) {
        setState(() => _updatingProductId = null);
      }
    }
  }

  Future<void> _editPriceInline(Product product) async {
    final priceCtrl = TextEditingController(text: product.pricePerUnit.toString());
    final newPrice = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Price'),
        content: TextField(
          controller: priceCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Price per unit'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final parsed = double.tryParse(priceCtrl.text.trim());
              if (parsed == null || parsed <= 0) return;
              Navigator.pop(ctx, parsed);
            },
            child: Text('Update'),
          ),
        ],
      ),
    );

    if (newPrice == null) return;
    if (_updatingProductId != null) return;

    setState(() => _updatingProductId = product.id);
    try {
      await context.read<ProductProvider>().updateProduct(
            product.id,
            _payloadFromProduct(product, pricePerUnit: newPrice),
          );
      _showMessage('Price updated.');
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _showMessage(message, backgroundColor: Colors.red);
    } finally {
      if (mounted) {
        setState(() => _updatingProductId = null);
      }
    }
  }

  Uint8List? _dataUriToBytes(String value) {
    if (!value.startsWith('data:image')) return null;
    final commaIndex = value.indexOf(',');
    if (commaIndex == -1) return null;

    try {
      return base64Decode(value.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _buildImageThumb(String image) {
    final bytes = _dataUriToBytes(image);
    return Container(
      width: 58,
      height: 58,
      margin: EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      clipBehavior: Clip.hardEdge,
      child: bytes != null
          ? Image.memory(bytes, fit: BoxFit.cover)
          : Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(Icons.broken_image),
            ),
    );
  }

  String _mimeFromPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  Future<List<String>> _pickImagesAsDataUris() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 75, maxWidth: 1200);
    if (picked.isEmpty) return [];

    final images = <String>[];
    for (final file in picked.take(5)) {
      final bytes = await file.readAsBytes();
      final mime = _mimeFromPath(file.path);
      images.add('data:$mime;base64,${base64Encode(bytes)}');
    }
    return images;
  }

  Future<void> _confirmDelete(Product product) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Product'),
        content: Text('Delete "${product.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Delete')),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await context.read<ProductProvider>().deleteProduct(product.id);
      _showMessage('Product deleted successfully.');
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _showMessage(message, backgroundColor: Colors.red);
    }
  }

  Future<void> _openProductDialog({Product? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(text: existing != null ? existing.pricePerUnit.toString() : '');
    final qtyCtrl = TextEditingController(text: existing != null ? existing.quantity.toString() : '');
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'kg');
    final categoryCtrl = TextEditingController(text: existing?.category ?? '');
    final addressCtrl = TextEditingController(text: existing?.location['address']?.toString() ?? '');

    final initialImages = <String>[];
    if (existing != null && existing.imageUrl.isNotEmpty) {
      initialImages.add(existing.imageUrl);
    }

    await showDialog(
      context: context,
      builder: (ctx) {
        var images = List<String>.from(initialImages);
        var isSubmitting = false;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: Text(existing == null ? 'Add Product' : 'Edit Product'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: InputDecoration(labelText: 'Name'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Name is required' : null,
                    ),
                    TextFormField(
                      controller: priceCtrl,
                      decoration: InputDecoration(labelText: 'Price'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Price is required';
                        if (double.tryParse(value) == null) return 'Enter a valid price';
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: qtyCtrl,
                      decoration: InputDecoration(labelText: 'Quantity'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Quantity is required';
                        if (int.tryParse(value) == null) return 'Enter a valid quantity';
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: unitCtrl,
                      decoration: InputDecoration(labelText: 'Unit (kg, dozen)'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Unit is required' : null,
                    ),
                    TextFormField(
                      controller: categoryCtrl,
                      decoration: InputDecoration(labelText: 'Category'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Category is required' : null,
                    ),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: InputDecoration(labelText: 'Farm Address'),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Farm address is required' : null,
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    final pickedImages = await _pickImagesAsDataUris();
                                    if (pickedImages.isEmpty) return;
                                    setDialogState(() {
                                      images = pickedImages;
                                    });
                                  },
                            icon: Icon(Icons.photo_library),
                            label: Text('Select Images'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Selected images: ${images.length}'),
                    ),
                    if (images.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: SizedBox(
                          height: 60,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: images.take(5).map(_buildImageThumb).toList(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text('Cancel')),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;

                        final productData = {
                          'name': nameCtrl.text.trim(),
                          'pricePerUnit': double.parse(priceCtrl.text.trim()),
                          'quantity': int.parse(qtyCtrl.text.trim()),
                          'unit': unitCtrl.text.trim(),
                          'category': categoryCtrl.text.trim(),
                          'location': {'coordinates': [0, 0], 'address': addressCtrl.text.trim()},
                          'images': images,
                        };

                        try {
                          setDialogState(() {
                            isSubmitting = true;
                          });

                          if (existing == null) {
                            await context.read<ProductProvider>().addProduct(productData);
                            _showMessage('Product added successfully.');
                          } else {
                            await context.read<ProductProvider>().updateProduct(existing.id, productData);
                            _showMessage('Product updated successfully.');
                          }

                          if (mounted) {
                            Navigator.pop(dialogContext);
                          }
                        } catch (e) {
                          final message = e.toString().replaceFirst('Exception: ', '');
                          _showMessage(message, backgroundColor: Colors.red);
                          setDialogState(() {
                            isSubmitting = false;
                          });
                        }
                      },
                child: isSubmitting
                    ? SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(existing == null ? 'Add' : 'Update'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final orderProvider = context.watch<OrderProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        drawer: Drawer(
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(color: Colors.green),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Farmer Menu', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text('Manage products, orders, and account', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.inventory_2),
                  title: Text('My Products'),
                  onTap: () {
                    Navigator.pop(context);
                    _jumpToTab(0);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.receipt_long),
                  title: Text('Orders'),
                  onTap: () {
                    Navigator.pop(context);
                    _jumpToTab(1);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.add_box),
                  title: Text('Add Product'),
                  onTap: () {
                    Navigator.pop(context);
                    _openProductDialog();
                  },
                ),
                ListTile(
                  leading: Icon(Icons.track_changes),
                  title: Text('Order Tracking'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen()));
                  },
                ),
                ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen()));
                  },
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  onTap: () async {
                    Navigator.pop(context);
                    await context.read<AuthProvider>().logout();
                    _showMessage('Logged out successfully.');
                  },
                ),
              ],
            ),
          ),
        ),
        appBar: AppBar(
          title: Text('Farmer Dashboard'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              icon: Icon(Icons.refresh),
              onPressed: () => context.read<ProductProvider>().fetchProducts(),
            ),
            IconButton(
              tooltip: 'Logout',
              icon: Icon(Icons.logout),
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                _showMessage('Logged out successfully.');
              },
            ),
          ],
          bottom: TabBar(tabs: [Tab(text: 'My Products'), Tab(text: 'Orders')]),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _openProductDialog,
                          icon: Icon(Icons.add),
                          label: Text('Add Product'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: productProvider.loading
                      ? Center(child: CircularProgressIndicator())
                      : productProvider.products.isEmpty
                          ? Center(child: Text('No products found. Add your first listing.'))
                           : ListView.builder(
                               itemCount: productProvider.products.length,
                               itemBuilder: (ctx, i) {
                                 final product = productProvider.products[i];
                                final isUpdating = _updatingProductId == product.id;
                                final previewImages = product.images.isNotEmpty
                                    ? product.images
                                    : (product.imageUrl.isNotEmpty ? [product.imageUrl] : <String>[]);

                                return Card(
                                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 64,
                                              height: 64,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(10),
                                                color: Colors.grey.shade200,
                                              ),
                                              clipBehavior: Clip.hardEdge,
                                              child: product.imageUrl.isNotEmpty
                                                  ? Image.network(
                                                      product.imageUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __, ___) => Icon(Icons.agriculture),
                                                    )
                                                  : Icon(Icons.agriculture),
                                            ),
                                            SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(product.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                                  SizedBox(height: 4),
                                                  Text('Category: ${product.category}'),
                                                  Text('Location: ${product.location['address'] ?? ''}'),
                                                ],
                                              ),
                                            ),
                                            PopupMenuButton<String>(
                                              onSelected: (value) {
                                                if (value == 'edit') {
                                                  _openProductDialog(existing: product);
                                                }
                                                if (value == 'delete') {
                                                  _confirmDelete(product);
                                                }
                                              },
                                              itemBuilder: (context) => [
                                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                                PopupMenuItem(value: 'delete', child: Text('Delete')),
                                              ],
                                            ),
                                          ],
                                        ),
                                        if (previewImages.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 10),
                                            child: SizedBox(
                                              height: 60,
                                              child: ListView(
                                                scrollDirection: Axis.horizontal,
                                                children: previewImages.take(5).map(_buildImageThumb).toList(),
                                              ),
                                            ),
                                          ),
                                        SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text('Price: \$${product.pricePerUnit.toStringAsFixed(2)} / ${product.unit}'),
                                            ),
                                            TextButton.icon(
                                              onPressed: isUpdating ? null : () => _editPriceInline(product),
                                              icon: Icon(Icons.edit, size: 18),
                                              label: Text('Edit Price'),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Text('Quantity:'),
                                            SizedBox(width: 8),
                                            IconButton(
                                              onPressed: isUpdating ? null : () => _updateQuantityInline(product, product.quantity - 1),
                                              icon: Icon(Icons.remove_circle_outline),
                                            ),
                                            Text('${product.quantity}', style: TextStyle(fontWeight: FontWeight.bold)),
                                            IconButton(
                                              onPressed: isUpdating ? null : () => _updateQuantityInline(product, product.quantity + 1),
                                              icon: Icon(Icons.add_circle_outline),
                                            ),
                                            if (isUpdating) ...[
                                              SizedBox(width: 8),
                                              SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                 );
                               },
                             ),
                ),
              ],
            ),
            FutureBuilder(
              future: orderProvider.fetchMyOrders(),
              builder: (ctx, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (orderProvider.orders.isEmpty) {
                  return Center(child: Text('No orders yet.'));
                }

                return ListView.builder(
                  itemCount: orderProvider.orders.length,
                  itemBuilder: (ctx, i) {
                    final order = orderProvider.orders[i];
                    return ListTile(
                      title: Text('Order #${order.id.substring(0, 6)}'),
                      subtitle: Text('Status: ${order.status} | Total: \$${order.totalAmount}'),
                      trailing: DropdownButton<String>(
                        value: order.status,
                        items: ['pending', 'confirmed', 'delivered', 'cancelled']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (newStatus) => orderProvider.updateOrderStatus(order.id, newStatus!),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
