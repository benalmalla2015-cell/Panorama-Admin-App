import 'dart:io';
import 'package:dio/dio.dart';

/// Lightweight Laravel API client for Yanabie product picker.
class LaravelApi {
  // Production URL - connects to main e-commerce backend on live server
  static const String baseUrl = 'https://yanabieperfumes.com';
  // For local development with AI backend: 'http://localhost:8000'

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Accept': 'application/json',
      'X-localization': 'ar',
    },
  ));

  Future<List<Map<String, dynamic>>> searchProducts(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      print('Searching products with query: $query');
      final res = await _dio.get(
        '/api/v1/products/suggestion-product',
        queryParameters: {
          'name': query,
          'guest_id': '1',
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'X-localization': 'ar',
          },
        ),
      );
      print('Search response status: ${res.statusCode}');
      print('Search response data: ${res.data}');
      
      final data = res.data;
      List<dynamic> list = [];
      
      // Handle different response formats
      if (data is List) {
        list = data;
        print('Response is List with ${list.length} items');
      } else if (data is Map) {
        print('Response is Map with keys: ${data.keys}');
        if (data['products'] is List) {
          list = data['products'] as List;
          print('Found products list with ${list.length} items');
        } else if (data['data'] is List) {
          list = data['data'] as List;
          print('Found data list with ${list.length} items');
        } else if (data['suggestions'] is List) {
          list = data['suggestions'] as List;
          print('Found suggestions list with ${list.length} items');
        } else {
          print('No recognized list field in response');
        }
      } else {
        print('Unexpected response type: ${data.runtimeType}');
      }
      
      if (list.isEmpty && query.trim().isNotEmpty) {
        try {
          final fallbackRes = await _dio.get(
            '/api/v1/products/search',
            queryParameters: {
              'name': query,
              'guest_id': '1',
              'limit': '10',
              'offset': '0',
            },
          );
          final fallbackData = fallbackRes.data;
          if (fallbackData is Map) {
            final fallbackProducts = fallbackData['products'] ?? fallbackData['data'] ?? [];
            if (fallbackProducts is List) {
              list = fallbackProducts;
              print('Fallback search returned ${list.length} items');
            }
          }
        } catch (e) {
          print('Fallback search error: $e');
        }
      }
      
      final result = list
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      print('Final result count: ${result.length}');
      return result;
    } catch (e) {
      print('Search products error: $e');
      print('Error type: ${e.runtimeType}');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getProduct(int id) async {
    try {
      final res = await _dio.get('/api/v1/products/details-by-id/$id?guest_id=1');
      if (res.data is Map<String, dynamic>) {
        return res.data as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// Upload image to Laravel backend and return the URL
  Future<String> uploadImage(File imageFile, {String? filename}) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: filename ?? 'panorama_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      });

      final res = await _dio.post(
        '/api/v1/admin/panorama/upload',
        data: formData,
      );

      // Handle different response formats
      if (res.data is Map<String, dynamic>) {
        final data = res.data as Map<String, dynamic>;
        // Try common response structures
        if (data['url'] is String) {
          return data['url'] as String;
        } else if (data['image'] is String) {
          return data['image'] as String;
        } else if (data['data'] is Map && data['data']['url'] is String) {
          return data['data']['url'] as String;
        } else if (data['data'] is Map && data['data']['image'] is String) {
          return data['data']['image'] as String;
        }
      }
      
      throw Exception('Invalid response format from upload endpoint');
    } catch (e) {
      print('Upload image error: $e');
      throw Exception('Failed to upload image: $e');
    }
  }
}
