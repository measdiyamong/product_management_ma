import 'product.dart';

// Model: CartItem - one product in the cart
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });

  // Calculate subtotal for this item
  double get subtotal => product.price * quantity;
}

// Model: Cart - local cart managed in memory
class Cart {
  // Map: product_id => CartItem
  final Map<int, CartItem> _items = {};

  // Add product to cart or increase quantity
  void addItem({required Product product, required int quantity}) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
  }

  // Update quantity of an existing cart item
  void updateQuantity({required int productId, required int quantity}) {
    if (_items.containsKey(productId)) {
      if (quantity <= 0) {
        _items.remove(productId);
      } else {
        _items[productId]!.quantity = quantity;
      }
    }
  }

  // Remove a specific item
  void removeItem(int productId) {
    _items.remove(productId);
  }

  // Clear all items
  void clear() {
    _items.clear();
  }

  // Get all items as a list
  List<CartItem> get items => _items.values.toList();

  // Check if cart is empty
  bool get isEmpty => _items.isEmpty;

  // Calculate total price of all items
  double get totalPrice {
    double total = 0;
    for (final item in _items.values) {
      total += item.subtotal;
    }
    return total;
  }

  // Display cart contents
  void display() {
    if (isEmpty) {
      print('  Cart is empty.');
      return;
    }
    print('  -----------------------------------------------');
    print('  ${_pad("Product", 20)} ${_pad("Qty", 5)} ${_pad("Price", 8)} Subtotal');
    print('  -----------------------------------------------');
    for (final item in _items.values) {
      print(
        '  ${_pad(item.product.name, 20)} '
        '${_pad(item.quantity.toString(), 5)} '
        '\$${_pad(item.product.price.toStringAsFixed(2), 7)} '
        '\$${item.subtotal.toStringAsFixed(2)}',
      );
    }
    print('  -----------------------------------------------');
    print('  TOTAL: \$${totalPrice.toStringAsFixed(2)}');
  }

  // Helper to pad strings for table alignment
  String _pad(String text, int width) {
    if (text.length >= width) return text.substring(0, width);
    return text.padRight(width);
  }

  // Convert cart to JSON format for API order request
  List<Map<String, dynamic>> toOrderJson() {
    return _items.values
        .map((item) => {'product_id': item.product.id, 'quantity': item.quantity})
        .toList();
  }
}
