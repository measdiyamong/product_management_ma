import '../models/order.dart';
import 'api_service.dart';

// OrderService: handles order API calls
class OrderService {
  // Place an order with cart items
  static Future<Map<String, dynamic>> placeOrder({
    required List<Map<String, dynamic>> items,
    required String token,
  }) async {
    final response = await ApiService.post(
      '/orders',
      {'items': items},
      token: token,
    );
    return response;
  }

  // Get order history
  static Future<List<Order>> getOrders({required String token}) async {
    final list = await ApiService.getList('/orders', token);
    return list.map((json) => Order.fromJson(json)).toList();
  }

  // Get order details (receipt)
  static Future<Order> getOrderById({
    required int id,
    required String token,
  }) async {
    final json = await ApiService.get('/orders/$id', token);
    return Order.fromJson(json);
  }
}
