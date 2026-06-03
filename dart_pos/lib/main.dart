import 'dart:io';
import 'models/user.dart';
import 'models/cart.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/order_service.dart';

// Global state
User? currentUser;
final Cart cart = Cart();

// ─────────────────────────────────────────
// MAIN ENTRY POINT
// ─────────────────────────────────────────
Future<void> main() async {
  printBanner();

  while (true) {
    if (currentUser == null) {
      await showLoginMenu();
    } else if (currentUser!.isAdmin) {
      await showAdminMenu();
    } else {
      await showSaleMenu();
    }
  }
}

// ─────────────────────────────────────────
// BANNER
// ─────────────────────────────────────────
void printBanner() {
  print('');
  print('  ╔══════════════════════════════════╗');
  print('  ║     DART CONSOLE POS SYSTEM      ║');
  print('  ╚══════════════════════════════════╝');
  print('');
}

// ─────────────────────────────────────────
// LOGIN MENU
// ─────────────────────────────────────────
Future<void> showLoginMenu() async {
  print('\n  ── MAIN MENU ──────────────────');
  print('  1. Login');
  print('  0. Exit');
  print('  ─────────────────────────────');

  final choice = readMenuChoice('  Select: ', {'1', '0'});

  switch (choice) {
    case '1':
      await doLogin();
      break;
    case '0':
      print('\n  Goodbye!\n');
      exit(0);
    default:
      print('  [!] Invalid option.');
  }
}

Future<void> doLogin() async {
  print('\n  ── LOGIN ──');
  final username = readRequiredInput('  Username: ');
  final password = readRequiredInput('  Password: ');

  try {
    currentUser = await AuthService.login(
      username: username,
      password: password,
    );
    print('\n  [✓] Welcome, ${currentUser!.username}! (${currentUser!.role})');
  } catch (e) {
    print('  [✗] Login failed: $e');
  }
}

// ─────────────────────────────────────────
// ADMIN MENU
// ─────────────────────────────────────────
Future<void> showAdminMenu() async {
  print('\n  ── ADMIN MENU ─────────────────');
  print('  1.  View All Products');
  print('  2.  View Product Details');
  print('  3.  Search Products');
  print('  4.  Add Product');
  print('  5.  Update Product');
  print('  6.  Delete Product');
  print('  7.  Manage Stock');
  print('  8.  View All Orders');
  print('  9.  View Order Details');
  print('  0.  Logout');
  print('  ─────────────────────────────');

  final choice = readMenuChoice(
    '  Select: ',
    {'1', '2', '3', '4', '5', '6', '7', '8', '9', '0'},
  );

  switch (choice) {
    case '1':
      await viewAllProducts();
      break;
    case '2':
      await viewProductDetails();
      break;
    case '3':
      await searchProducts();
      break;
    case '4':
      await addProduct();
      break;
    case '5':
      await updateProduct();
      break;
    case '6':
      await deleteProduct();
      break;
    case '7':
      await manageStock();
      break;
    case '8':
      await viewAllOrders();
      break;
    case '9':
      await viewOrderDetails();
      break;
    case '0':
      await doLogout();
      break;
    default:
      print('  [!] Invalid option.');
  }
}

// ─────────────────────────────────────────
// SALE MENU
// ─────────────────────────────────────────
Future<void> showSaleMenu() async {
  final cartCount = cart.items.length;
  print('\n  ── SALE MENU ──────────────────');
  print('  1.  View All Products');
  print('  2.  View Product Details');
  print('  3.  Search Products');
  print('  4.  Add Product to Cart');
  print('  5.  View Cart${cartCount > 0 ? " ($cartCount items)" : ""}');
  print('  6.  Update Cart Quantity');
  print('  7.  Remove from Cart');
  print('  8.  Clear Cart');
  print('  9.  Place Order');
  print('  10. Order History');
  print('  11. View Receipt');
  print('  0.  Logout');
  print('  ─────────────────────────────');

  final choice = readMenuChoice(
    '  Select: ',
    {'1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '0'},
  );

  switch (choice) {
    case '1':
      await viewAllProducts();
      break;
    case '2':
      await viewProductDetails();
      break;
    case '3':
      await searchProducts();
      break;
    case '4':
      await addToCart();
      break;
    case '5':
      viewCart();
      break;
    case '6':
      updateCartQuantity();
      break;
    case '7':
      removeFromCart();
      break;
    case '8':
      clearCart();
      break;
    case '9':
      await placeOrder();
      break;
    case '10':
      await viewOrderHistory();
      break;
    case '11':
      await viewReceipt();
      break;
    case '0':
      await doLogout();
      break;
    default:
      print('  [!] Invalid option.');
  }
}

// ─────────────────────────────────────────
// SHARED: PRODUCT FEATURES
// ─────────────────────────────────────────

Future<void> viewAllProducts() async {
  print('\n  ── ALL PRODUCTS ───────────────');
  try {
    final products = await ProductService.getAllProducts(token: currentUser!.token);
    if (products.isEmpty) {
      print('  No products found.');
      return;
    }
    print('  ${"ID".padRight(5)} ${"Name".padRight(22)} ${"Price".padRight(10)} ${"Stock".padRight(6)} Category');
    print('  ' + '─' * 60);
    for (final p in products) {
      print(
        '  ${p.id.toString().padRight(5)} '
        '${p.name.padRight(22)} '
        '\$${p.price.toStringAsFixed(2).padRight(9)} '
        '${p.stock.toString().padRight(6)} '
        '${p.categoryName}',
      );
    }
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> viewProductDetails() async {
  final id = readIntInput('  Enter Product ID: ', min: 1);
  try {
    final product = await ProductService.getProductById(
        id: id, token: currentUser!.token);
    print('\n  ── PRODUCT DETAILS ────────────');
    product.display();
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> searchProducts() async {
  final keyword = readRequiredInput('  Search keyword: ');
  try {
    final products = await ProductService.searchProducts(
        keyword: keyword, token: currentUser!.token);
    if (products.isEmpty) {
      print('  No products found for "$keyword".');
      return;
    }
    print('\n  ── SEARCH RESULTS ─────────────');
    for (final p in products) {
      print('  [${p.id}] ${p.name} - \$${p.price.toStringAsFixed(2)} (Stock: ${p.stock})');
    }
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

// ─────────────────────────────────────────
// ADMIN: PRODUCT MANAGEMENT
// ─────────────────────────────────────────

Future<void> addProduct() async {
  print('\n  ── ADD PRODUCT ────────────────');
  final name = readRequiredInput('  Name        : ');
  final desc = readInput('  Description : ');
  final price = readDoubleInput('  Price       : ', min: 0.01);
  final stock = readIntInput('  Stock       : ', min: 0);
  final catId = readOptionalIntInput('  Category ID : ', min: 1);

  try {
    final msg = await ProductService.addProduct(
      name: name,
      description: desc,
      price: price,
      stock: stock,
      categoryId: catId,
      token: currentUser!.token,
    );
    print('  [✓] $msg');
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> updateProduct() async {
  print('\n  ── UPDATE PRODUCT ─────────────');
  final id = readIntInput('  Product ID  : ', min: 1);

  try {
    final product = await ProductService.getProductById(
        id: id, token: currentUser!.token);
    print('  Current: ${product.name} | \$${product.price} | Stock: ${product.stock}');
  } catch (e) {
    print('  [✗] Product not found: $e');
    return;
  }

  final name = readRequiredInput('  New Name        : ');
  final desc = readInput('  New Description : ');
  final price = readDoubleInput('  New Price       : ', min: 0.01);
  final stock = readIntInput('  New Stock       : ', min: 0);
  final catId = readOptionalIntInput('  New Category ID : ', min: 1);

  try {
    final msg = await ProductService.updateProduct(
      id: id,
      name: name,
      description: desc,
      price: price,
      stock: stock,
      categoryId: catId,
      token: currentUser!.token,
    );
    print('  [✓] $msg');
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> deleteProduct() async {
  final id = readIntInput('  Product ID to delete: ', min: 1);

  final confirm = readYesNo('  Confirm delete? (yes/no): ');
  if (!confirm) {
    print('  [!] Cancelled.');
    return;
  }

  try {
    final msg = await ProductService.deleteProduct(
        id: id, token: currentUser!.token);
    print('  [✓] $msg');
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> manageStock() async {
  final id = readIntInput('  Product ID: ', min: 1);
  final stock = readIntInput('  New Stock Quantity: ', min: 0);
  try {
    final msg = await ProductService.updateStock(
        id: id, stock: stock, token: currentUser!.token);
    print('  [✓] $msg');
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

// ─────────────────────────────────────────
// ADMIN: ORDER MANAGEMENT
// ─────────────────────────────────────────

Future<void> viewAllOrders() async {
  print('\n  ── ALL ORDERS ─────────────────');
  try {
    final orders = await OrderService.getOrders(token: currentUser!.token);
    if (orders.isEmpty) {
      print('  No orders found.');
      return;
    }
    print('  ${"ID".padRight(6)} ${"Customer".padRight(15)} ${"Total".padRight(10)} ${"Status".padRight(12)} Date');
    print('  ' + '─' * 65);
    for (final o in orders) {
      print(
        '  ${o.id.toString().padRight(6)} '
        '${o.username.padRight(15)} '
        '\$${o.totalPrice.toStringAsFixed(2).padRight(9)} '
        '${o.status.padRight(12)} '
        '${o.createdAt}',
      );
    }
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> viewOrderDetails() async {
  final id = readIntInput('  Enter Order ID: ', min: 1);
  try {
    final order = await OrderService.getOrderById(
        id: id, token: currentUser!.token);
    order.printReceipt();
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

// ─────────────────────────────────────────
// SALE: CART FEATURES (LOCAL)
// ─────────────────────────────────────────

Future<void> addToCart() async {
  final id = readIntInput('  Product ID: ', min: 1);
  final qty = readIntInput('  Quantity: ', min: 1);

  try {
    final product = await ProductService.getProductById(
        id: id, token: currentUser!.token);

    if (product.stock < qty) {
      print('  [!] Not enough stock. Available: ${product.stock}');
      return;
    }

    cart.addItem(product: product, quantity: qty);
    print('  [✓] Added ${product.name} x$qty to cart.');
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

void viewCart() {
  print('\n  ── YOUR CART ──────────────────');
  cart.display();
}

void updateCartQuantity() {
  if (cart.isEmpty) {
    print('  [!] Cart is empty.');
    return;
  }
  viewCart();
  final id = readIntInput('  Product ID to update: ', min: 1);
  final qty = readIntInput('  New Quantity (0 to remove): ', min: 0);
  cart.updateQuantity(productId: id, quantity: qty);
  print('  [✓] Cart updated.');
}

void removeFromCart() {
  if (cart.isEmpty) {
    print('  [!] Cart is empty.');
    return;
  }
  viewCart();
  final id = readIntInput('  Product ID to remove: ', min: 1);
  cart.removeItem(id);
  print('  [✓] Item removed from cart.');
}

void clearCart() {
  if (cart.isEmpty) {
    print('  [!] Cart is already empty.');
    return;
  }
  final confirm = readYesNo('  Clear all items? (yes/no): ');
  if (confirm) {
    cart.clear();
    print('  [✓] Cart cleared.');
  } else {
    print('  [!] Cancelled.');
  }
}

// ─────────────────────────────────────────
// SALE: ORDER
// ─────────────────────────────────────────

Future<void> placeOrder() async {
  if (cart.isEmpty) {
    print('  [!] Cart is empty. Add products first.');
    return;
  }

  print('\n  ── ORDER SUMMARY ──────────────');
  cart.display();
  final confirm = readYesNo('  Confirm order? (yes/no): ');
  if (!confirm) {
    print('  [!] Order cancelled.');
    return;
  }

  try {
    final result = await OrderService.placeOrder(
      items: cart.toOrderJson(),
      token: currentUser!.token,
    );
    print('\n  [✓] ${result['message']}');
    print('  Order ID   : ${result['order_id']}');
    print('  Total Price: \$${double.parse(result['total_price'].toString()).toStringAsFixed(2)}');
    cart.clear();
    print('  Cart cleared.');
  } catch (e) {
    print('  [✗] Order failed: $e');
  }
}

Future<void> viewOrderHistory() async {
  print('\n  ── ORDER HISTORY ──────────────');
  try {
    final orders = await OrderService.getOrders(token: currentUser!.token);
    if (orders.isEmpty) {
      print('  No orders yet.');
      return;
    }
    for (final o in orders) {
      print('  [${o.id}] \$${o.totalPrice.toStringAsFixed(2)} - ${o.status} - ${o.createdAt}');
    }
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

Future<void> viewReceipt() async {
  final id = readIntInput('  Enter Order ID: ', min: 1);
  try {
    final order = await OrderService.getOrderById(
        id: id, token: currentUser!.token);
    order.printReceipt();
  } catch (e) {
    print('  [✗] Error: $e');
  }
}

// ─────────────────────────────────────────
// LOGOUT
// ─────────────────────────────────────────

Future<void> doLogout() async {
  try {
    await AuthService.logout(token: currentUser!.token);
  } catch (_) {}
  print('\n  [✓] Logged out. Goodbye, ${currentUser!.username}!');
  currentUser = null;
  cart.clear();
}

// ─────────────────────────────────────────
// HELPER: Read user input from console
// ─────────────────────────────────────────
String readInput(String prompt) {
  stdout.write(prompt);
  return (stdin.readLineSync() ?? '').trim();
}

String readRequiredInput(String prompt) {
  while (true) {
    final value = readInput(prompt);
    if (value.isNotEmpty) {
      return value;
    }
    print('  [!] This field is required.');
  }
}

String readMenuChoice(String prompt, Set<String> validChoices) {
  while (true) {
    final value = readInput(prompt);
    if (validChoices.contains(value)) {
      return value;
    }
    print('  [!] Invalid option. Please try again.');
  }
}

int readIntInput(String prompt, {int? min, int? max}) {
  while (true) {
    final value = int.tryParse(readInput(prompt));
    if (value != null &&
        (min == null || value >= min) &&
        (max == null || value <= max)) {
      return value;
    }

    if (min != null && max != null) {
      print('  [!] Enter a whole number from $min to $max.');
    } else if (min != null) {
      print('  [!] Enter a whole number greater than or equal to $min.');
    } else if (max != null) {
      print('  [!] Enter a whole number less than or equal to $max.');
    } else {
      print('  [!] Enter a valid whole number.');
    }
  }
}

int? readOptionalIntInput(String prompt, {int? min, int? max}) {
  while (true) {
    final raw = readInput(prompt);
    if (raw.isEmpty) {
      return null;
    }

    final value = int.tryParse(raw);
    if (value != null &&
        (min == null || value >= min) &&
        (max == null || value <= max)) {
      return value;
    }

    if (min != null && max != null) {
      print('  [!] Enter a whole number from $min to $max, or leave blank.');
    } else if (min != null) {
      print('  [!] Enter a whole number greater than or equal to $min, or leave blank.');
    } else if (max != null) {
      print('  [!] Enter a whole number less than or equal to $max, or leave blank.');
    } else {
      print('  [!] Enter a valid whole number, or leave blank.');
    }
  }
}

double readDoubleInput(String prompt, {double? min, double? max}) {
  while (true) {
    final value = double.tryParse(readInput(prompt));
    if (value != null &&
        (min == null || value >= min) &&
        (max == null || value <= max)) {
      return value;
    }

    if (min != null && max != null) {
      print('  [!] Enter a number from $min to $max.');
    } else if (min != null) {
      print('  [!] Enter a number greater than or equal to $min.');
    } else if (max != null) {
      print('  [!] Enter a number less than or equal to $max.');
    } else {
      print('  [!] Enter a valid number.');
    }
  }
}

bool readYesNo(String prompt) {
  while (true) {
    final value = readInput(prompt).toLowerCase();
    if (value == 'yes' || value == 'y') {
      return true;
    }
    if (value == 'no' || value == 'n') {
      return false;
    }
    print('  [!] Please enter yes or no.');
  }
}
