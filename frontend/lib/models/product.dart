class Product {
  final String id, name, farmerId, farmerName, category, unit, imageUrl;
  final List<String> images;
  final double pricePerUnit;
  final int quantity;
  final bool isAvailable;
  final Map<String, dynamic> location;
  Product({
    required this.id,
    required this.name,
    required this.farmerId,
    required this.farmerName,
    required this.pricePerUnit,
    required this.quantity,
    required this.unit,
    required this.category,
    required this.imageUrl,
    required this.images,
    required this.isAvailable,
    required this.location,
  });
  factory Product.fromJson(Map<String, dynamic> json) {
    final farmer = json['farmerInfo'] ?? json['farmer'];
    final parsedImages = (json['images'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    return Product(
      id: json['_id'],
      name: json['name'],
      farmerId: json['farmer'] is String ? json['farmer'] : json['farmer']['_id'],
      farmerName: farmer != null ? farmer['name'] : '',
      pricePerUnit: (json['pricePerUnit'] as num).toDouble(),
      quantity: json['quantity'],
      unit: json['unit'] ?? 'kg',
      category: json['category'] ?? '',
      imageUrl: parsedImages.isNotEmpty ? parsedImages[0] : '',
      images: parsedImages,
      isAvailable: json['isAvailable'],
      location: json['location'],
    );
  }
}