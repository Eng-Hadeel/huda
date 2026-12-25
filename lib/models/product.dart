class Product {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;
  final int stock;

  const Product({this.id, required this.name, required this.description,
    required this.price, required this.image, required this.category, this.stock = 20});

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'description': description,
    'price': price, 'image': image, 'category': category, 'stock': stock};

  factory Product.fromMap(Map<String, Object?> m) => Product(
    id: m['id'] as int?, name: m['name'] as String,
    description: m['description'] as String, price: (m['price'] as num).toDouble(),
    image: m['image'] as String, category: m['category'] as String,
    stock: m['stock'] as int? ?? 20);
}
