import '../models/product.dart';
import 'api_service.dart';

// ProductService: handles all product-related API calls
class ProductService {
  // Get all products
  static Future<List<Product>> getAllProducts({required String token}) async {
    final list = await ApiService.getList('/products', token);
    return list.map((json) => Product.fromJson(json)).toList();
  }

  // Get one product by ID
  static Future<Product> getProductById({
    required int id,
    required String token,
  }) async {
    final json = await ApiService.get('/products/$id', token);
    return Product.fromJson(json);
  }

  // Search products by name
  static Future<List<Product>> searchProducts({
    required String keyword,
    required String token,
  }) async {
    final query = Uri(queryParameters: {'q': keyword}).query;
    final list = await ApiService.getList('/products/search?$query', token);
    return list.map((json) => Product.fromJson(json)).toList();
  }

  // Add new product (Admin only)
  static Future<String> addProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required int? categoryId,
    required String token,
  }) async {
    final response = await ApiService.post(
      '/products',
      {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category_id': categoryId,
      },
      token: token,
    );
    return response['message'];
  }

  // Update product (Admin only)
  static Future<String> updateProduct({
    required int id,
    required String name,
    required String description,
    required double price,
    required int stock,
    required int? categoryId,
    required String token,
  }) async {
    final response = await ApiService.put(
      '/products/$id',
      {
        'name': name,
        'description': description,
        'price': price,
        'stock': stock,
        'category_id': categoryId,
      },
      token,
    );
    return response['message'];
  }

  // Delete product (Admin only)
  static Future<String> deleteProduct({
    required int id,
    required String token,
  }) async {
    final response = await ApiService.delete('/products/$id', token);
    return response['message'];
  }

  // Update stock quantity (Admin only)
  static Future<String> updateStock({
    required int id,
    required int stock,
    required String token,
  }) async {
    final response = await ApiService.patch(
      '/products/$id/stock',
      {'stock': stock},
      token,
    );
    return response['message'];
  }
}
