import '../models/user.dart';
import 'api_service.dart';

// AuthService: handles login and logout API calls
class AuthService {
  // Login with username and password
  static Future<User> login({
    required String username,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/login',
      {'username': username, 'password': password},
    );
    return User.fromJson(response);
  }

  // Logout - tells server (server just acknowledges)
  static Future<void> logout({required String token}) async {
    await ApiService.post('/auth/logout', {}, token: token);
  }
}
