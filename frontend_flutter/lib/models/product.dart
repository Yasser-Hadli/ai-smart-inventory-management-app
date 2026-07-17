class Product {
  final String id;
  final String name;
  final String imagePath;
  final int quantity;
  final DateTime? lastAddedDate;
  final String description;
  final double price;
  final String category;
  final double totalValue;

  Product({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.quantity,
    this.lastAddedDate,
    required this.description,
    required this.price,
    required this.category,
    required this.totalValue,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      imagePath: _getImagePathForProduct(json['name'] ?? ''),
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
      lastAddedDate: json['last_added_date'] != null
          ? DateTime.tryParse(json['last_added_date']) ?? null
          : null,
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      totalValue: (json['total_value'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static String _getImagePathForProduct(String productName) {
    if (productName.contains('Cannon')) {
      return 'assets/images/cannon.png';
    } else if (productName.contains('Halo 2s')) {
      return 'assets/images/halo2s.png';
    } else if (productName.contains('Halo Lite')) {
      return 'assets/images/haloLite.png';
    } else {
      return 'assets/images/unknown_product.png';
    }
  }

  // Sample data for demonstration
  static List<Product> get sampleProducts => [
    Product(
      id: '1',
      name: 'Cannon 18D OCW5183EC53',
      imagePath: 'assets/images/cannon.png',
      quantity: 15,
      lastAddedDate: DateTime(2024, 1, 15),
      description:
          'Powerful wireless speaker with premium sound quality and long battery life',
      price: 129.99,
      category: 'Speakers',
      totalValue: 129.99 * 15,
    ),
    Product(
      id: '2',
      name: 'Halo 2s OEPE21P',
      imagePath: 'assets/images/halo2s.png',
      quantity: 8,
      lastAddedDate: DateTime(2024, 1, 10),
      description:
          'Advanced wireless earbuds with noise cancellation and premium audio',
      price: 89.99,
      category: 'Earbuds',
      totalValue: 89.99 * 8,
    ),
    Product(
      id: '3',
      name: 'Halo Lite OEP320',
      imagePath: 'assets/images/haloLite.png',
      quantity: 22,
      lastAddedDate: DateTime(2024, 1, 20),
      description:
          'Lightweight wireless earbuds with comfortable fit and clear audio',
      price: 59.99,
      category: 'Earbuds',
      totalValue: 59.99 * 22,
    ),
  ];
}
