import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_globals.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../services/location_service.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'order_tracking.dart';
import 'profile_screen.dart';

class BuyerHome extends StatefulWidget {
  @override
  State<BuyerHome> createState() => _BuyerHomeState();
}

class _BuyerHomeState extends State<BuyerHome> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String? _lat;
  String? _lng;
  bool _isLocating = false;
  bool _filtersExpanded = false;
  final TextEditingController _minPriceCtrl = TextEditingController();
  final TextEditingController _maxPriceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<ProductProvider>(context, listen: false).fetchProducts();
  }

  @override
  void dispose() {
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openMarket() {
    _selectTab(0);
    Navigator.pop(context);
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    _showMessage('Logged out successfully.');
  }

  Future<void> _applyFilters() async {
    final minPriceText = _minPriceCtrl.text.trim();
    final maxPriceText = _maxPriceCtrl.text.trim();
    final minPrice = minPriceText.isEmpty ? null : double.tryParse(minPriceText);
    final maxPrice = maxPriceText.isEmpty ? null : double.tryParse(maxPriceText);

    if (minPriceText.isNotEmpty && minPrice == null) {
      _showMessage('Minimum price is invalid.', backgroundColor: Colors.red);
      return;
    }
    if (maxPriceText.isNotEmpty && maxPrice == null) {
      _showMessage('Maximum price is invalid.', backgroundColor: Colors.red);
      return;
    }
    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      _showMessage('Minimum price cannot be greater than maximum price.', backgroundColor: Colors.red);
      return;
    }

    await context.read<ProductProvider>().fetchProducts(
          lat: _lat,
          lng: _lng,
          category: _selectedCategory == 'All' ? null : _selectedCategory,
          minPrice: minPrice,
          maxPrice: maxPrice,
        );
  }

  Future<void> _useMyLocation() async {
    setState(() => _isLocating = true);
    try {
      final position = await LocationService.getCurrentLocation();
      setState(() {
        _lat = position.latitude.toString();
        _lng = position.longitude.toString();
      });
      await _applyFilters();
      _showMessage('Location filter enabled.');
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _showMessage(message, backgroundColor: Colors.red);
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  Future<void> _resetFilters() async {
    setState(() {
      _selectedCategory = 'All';
      _lat = null;
      _lng = null;
      _minPriceCtrl.clear();
      _maxPriceCtrl.clear();
    });
    await context.read<ProductProvider>().fetchProducts();
    _showMessage('Filters reset.');
  }

  void _showMessage(String message, {Color? backgroundColor}) {
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  String get _title {
    switch (_selectedIndex) {
      case 1:
        return 'Cart';
      case 2:
        return 'My Orders';
      case 3:
        return 'Profile';
      default:
        return 'Buyer Marketplace';
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final categories = <String>{'All'}..addAll(
        productProvider.products
            .map((p) => p.category.trim())
            .where((c) => c.isNotEmpty),
      );
    final categoryItems = categories.toList()..sort();
    if (!categoryItems.contains(_selectedCategory)) {
      _selectedCategory = 'All';
    }
    final visibleProducts = productProvider.products.where((product) {
      if (_searchQuery.trim().isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      return product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.farmerName.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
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
                    Text('Buyer Menu', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('Browse products and manage your orders', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              ListTile(
                leading: Icon(Icons.storefront),
                title: Text('Marketplace'),
                onTap: _openMarket,
              ),
              ListTile(
                leading: Icon(Icons.shopping_cart),
                title: Text('Cart'),
                onTap: () {
                  Navigator.pop(context);
                  _selectTab(1);
                },
              ),
              ListTile(
                leading: Icon(Icons.receipt_long),
                title: Text('My Orders'),
                onTap: () {
                  Navigator.pop(context);
                  _selectTab(2);
                },
              ),
              ListTile(
                leading: Icon(Icons.person),
                title: Text('Profile'),
                onTap: () {
                  Navigator.pop(context);
                  _selectTab(3);
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.logout),
                title: Text('Logout'),
                onTap: () async {
                  Navigator.pop(context);
                  await _logout();
                },
              ),
            ],
          ),
        ),
      ),
      appBar: _selectedIndex == 0
          ? AppBar(
              title: Text(_title),
              actions: [
                IconButton(
                  tooltip: 'Logout',
                  icon: Icon(Icons.logout),
                  onPressed: _logout,
                ),
                Stack(
                  children: [
                    IconButton(
                      icon: Icon(Icons.shopping_cart),
                      onPressed: () => _selectTab(1),
                    ),
                    if (cartProvider.items.isNotEmpty)
                      Positioned(
                        right: 5,
                        top: 5,
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.red,
                          child: Text('${cartProvider.items.length}', style: TextStyle(fontSize: 10)),
                        ),
                      ),
                  ],
                ),
              ],
            )
          : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Search products, categories, farmers',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    ExpansionTile(
                      key: ValueKey(_filtersExpanded),
                      initiallyExpanded: _filtersExpanded,
                      tilePadding: EdgeInsets.zero,
                      title: Text('Advanced Filters'),
                      onExpansionChanged: (expanded) {
                        setState(() => _filtersExpanded = expanded);
                      },
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: InputDecoration(labelText: 'Category'),
                          items: categoryItems
                              .map((category) => DropdownMenuItem(value: category, child: Text(category)))
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _selectedCategory = value);
                          },
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _minPriceCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(labelText: 'Min Price'),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _maxPriceCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(labelText: 'Max Price'),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _isLocating ? null : _useMyLocation,
                                icon: _isLocating
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : Icon(Icons.my_location),
                                label: Text(_lat == null ? 'Use My Location' : 'Location Enabled'),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _applyFilters,
                                icon: Icon(Icons.filter_alt),
                                label: Text('Apply Filters'),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: TextButton(
                                onPressed: _resetFilters,
                                child: Text('Reset'),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => productProvider.fetchProducts(),
                            icon: Icon(Icons.refresh),
                            label: Text('Refresh'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                  ],
                ),
              ),
              if (_lat != null && _lng != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: Icon(Icons.place, size: 16),
                      label: Text('Near me active'),
                      onDeleted: () {
                        setState(() {
                          _lat = null;
                          _lng = null;
                        });
                      },
                    ),
                  ),
                ),
              Expanded(
                child: productProvider.loading
                    ? Center(child: CircularProgressIndicator())
                    : visibleProducts.isEmpty
                        ? Center(child: Text('No products match your search.'))
                        : ListView.builder(
                            itemCount: visibleProducts.length,
                            itemBuilder: (ctx, i) => ProductCard(product: visibleProducts[i], isFarmerView: false),
                          ),
              ),
            ],
          ),
          CartScreen(onBack: () => _selectTab(0)),
          OrderTrackingScreen(onBack: () => _selectTab(0)),
          ProfileScreen(onBack: () => _selectTab(0)),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _selectTab,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Market'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
