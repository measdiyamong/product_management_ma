// Model: OrderItem
class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'],
      productName: json['product_name'],
      quantity: json['quantity'],
      unitPrice: double.parse(json['unit_price'].toString()),
    );
  }

  double get subtotal => unitPrice * quantity;
}

// Model: Order
class Order {
  final int id;
  final String username;
  final double totalPrice;
  final String status;
  final String createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.username,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // Items may not be included in list view
    List<OrderItem> itemList = [];
    if (json['items'] != null) {
      itemList = (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList();
    }

    return Order(
      id: json['id'],
      username: json['username'] ?? '',
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status'] ?? 'completed',
      createdAt: json['created_at'] ?? '',
      items: itemList,
    );
  }

  // Print receipt
  void printReceipt() {
    print('  ========================================');
    print('           RECEIPT - ORDER #$id           ');
    print('  ========================================');
    print('  Customer : $username');
    print('  Date     : $createdAt');
    print('  Status   : $status');
    print('  ----------------------------------------');
    if (items.isNotEmpty) {
      for (final item in items) {
        print(
          '  ${item.productName.padRight(20)} '
          'x${item.quantity.toString().padLeft(3)}  '
          '\$${item.subtotal.toStringAsFixed(2)}',
        );
      }
      print('  ----------------------------------------');
    }
    print('  TOTAL    : \$${totalPrice.toStringAsFixed(2)}');
    print('  ========================================');
  }
} 
