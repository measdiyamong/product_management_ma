// Model: Product
class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  int stock;
  final String categoryName;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.categoryName,
  });

  // Factory constructor - creates Product from JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: double.parse(json['price'].toString()),
      stock: json['stock'],
      categoryName: json['category_name'] ?? 'Uncategorized',
    );
  }

  // Display product info nicely
  void display() {
    print('  ID       : $id');
    print('  Name     : $name');
    print('  Price    : \$${price.toStringAsFixed(2)}');
    print('  Stock    : $stock');
    print('  Category : $categoryName');
    if (description.isNotEmpty) {
      print('  Desc     : $description');
    }
  }
}
