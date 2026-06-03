import 'dart:convert';
import 'package:http/http.dart' as http;

// ApiService: handles all HTTP communication with the backend
class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  // GET request
  static Future<Map<String, dynamic>> get(String endpoint, String token) async {
    try {
      final response = await http.get(
        _uri(endpoint),
        headers: _headers(token),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // GET request that returns a List
  static Future<List<dynamic>> getList(String endpoint, String token) async {
    try {
      final response = await http.get(
        _uri(endpoint),
        headers: _headers(token),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = _decodeJson(response);
        if (body is List) return body;
        throw Exception('Expected a list response');
      }
      final body = _decodeJson(response);
      throw Exception(_errorMessage(body, response.statusCode));
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // POST request
  static Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> data,
      {String token = ''}) async {
    try {
      final response = await http.post(
        _uri(endpoint),
        headers: _headers(token),
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // PUT request
  static Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> data, String token) async {
    try {
      final response = await http.put(
        _uri(endpoint),
        headers: _headers(token),
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // PATCH request
  static Future<Map<String, dynamic>> patch(
      String endpoint, Map<String, dynamic> data, String token) async {
    try {
      final response = await http.patch(
        _uri(endpoint),
        headers: _headers(token),
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // DELETE request
  static Future<Map<String, dynamic>> delete(
      String endpoint, String token) async {
    try {
      final response = await http.delete(
        _uri(endpoint),
        headers: _headers(token),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Build HTTP headers
  static Map<String, String> _headers(String token) {
    final headers = {'Content-Type': 'application/json'};
    if (token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Handle HTTP response - check status and parse JSON
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = _decodeJson(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is Map<String, dynamic>) return body;
      throw Exception('Expected an object response');
    }
    throw Exception(_errorMessage(body, response.statusCode));
  }

  static Uri _uri(String endpoint) => Uri.parse('$baseUrl$endpoint');

  static dynamic _decodeJson(http.Response response) {
    if (response.body.trim().isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid server response (${response.statusCode}): ${response.body}',
      );
    }
  }

  static String _errorMessage(dynamic body, int statusCode) {
    if (body is Map && body['message'] != null) {
      return body['message'].toString();
    }
    return 'Request failed ($statusCode)';
  }
}
